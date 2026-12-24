// Editorial commands. Every state change goes through a controlled database function or a plain
// editor-level UPDATE that the database's own rules check; the CLI adds no shortcuts.
import { readFileSync } from "node:fs";
import { CliError, all, editorId, one, transaction, type Id, type Session } from "./db.mts";
import { loadDataset } from "./datasets.mts";
import { importDataset } from "./importer.mts";
import { print, table } from "./output.mts";

export interface Args { positionals: string[]; values: Record<string, string | boolean | undefined> }

const str = (a: Args, k: string): string | undefined => (typeof a.values[k] === "string" ? (a.values[k] as string) : undefined);
function need(a: Args, k: string, what: string): string {
  const v = str(a, k);
  if (!v || !v.trim()) throw new CliError(`give ${what} with --${k}`);
  return v;
}
function arg(a: Args, i: number, what: string): string {
  const v = a.positionals[i];
  if (!v) throw new CliError(`name the ${what}`);
  return v;
}
function confirm(a: Args, action: string) {
  if (a.values.yes !== true) throw new CliError(`${action} changes what the site shows. Repeat the command with --yes to confirm.`);
}
const editorName = (a: Args) => str(a, "editor") ?? process.env.DISHVERSE_EDITOR;
function readJsonFile(path: string): unknown {
  try { return JSON.parse(readFileSync(path, "utf8")); } catch (e) { throw new CliError(`${path}: ${(e as Error).message}`); }
}

async function versionOf(s: Session, slug: string, versionNo?: string): Promise<{ recipe: Id; version: Id; version_no: number; is_synthetic: boolean }> {
  const row = await one<{ recipe: Id; version: Id; version_no: number; is_synthetic: boolean }>(s.db, `
    SELECT r.id AS recipe, v.id AS version, v.version_no, r.is_synthetic FROM content.recipe r JOIN content.recipe_version v ON v.recipe_id = r.id
     WHERE r.slug = $1 AND ($2::int IS NULL OR v.version_no = $2::int) ORDER BY v.version_no DESC LIMIT 1`, [slug, versionNo ?? null]);
  if (!row) throw new CliError(`no recipe "${slug}"${versionNo ? ` with version ${versionNo}` : ""}`);
  return row;
}
async function claimId(s: Session, key: string): Promise<Id> {
  const row = await one<{ id: Id }>(s.db, "SELECT id FROM content.claim WHERE claim_key = $1", [key]);
  if (!row) throw new CliError(`no claim ${key}`);
  return row.id;
}

export const commands: Record<string, { help: string; run: (s: Session, a: Args) => Promise<void> }> = {
  status: {
    help: "status                                  who you are connected as, the environment, and what the database holds",
    async run(s) {
      print(`connected as ${s.role} · environment: ${s.environment}`);
      table(await all(s.db, `
        SELECT 'variants' AS what, identity_status AS state, count(*)::int AS n FROM content.variant GROUP BY 2
        UNION ALL SELECT 'sources', read_status || CASE WHEN is_synthetic THEN ' (synthetic)' ELSE '' END, count(*)::int FROM content.source GROUP BY 2
        UNION ALL SELECT 'claims', evidence_status || CASE WHEN is_synthetic THEN ' (synthetic)' ELSE '' END, count(*)::int FROM content.claim GROUP BY 2
        UNION ALL SELECT 'recipes', s.status || CASE WHEN r.is_synthetic THEN ' (synthetic)' ELSE '' END, count(*)::int
          FROM content.version_state s JOIN content.recipe r ON r.id = s.recipe_id
         WHERE s.version_id = (SELECT max(id) FROM content.recipe_version WHERE recipe_id = r.id) GROUP BY 2
        UNION ALL SELECT 'live recipes', CASE WHEN r.is_synthetic THEN 'synthetic' ELSE 'real' END, count(*)::int
          FROM content.recipe_publication p JOIN content.recipe r ON r.id = p.recipe_id GROUP BY 2
        ORDER BY 1, 2`));
    },
  },
  "editor list": {
    help: "editor list",
    async run(s) { table(await all(s.db, "SELECT id, display_name FROM content.editor ORDER BY id")); },
  },
  "editor add": {
    help: "editor add <name>",
    async run(s, a) {
      const name = arg(a, 0, "editor");
      await s.db.query("INSERT INTO content.editor(display_name) VALUES ($1)", [name]);
      print(`added editor "${name}"`);
    },
  },
  import: {
    help: "import <dataset folder> [--dry-run]     create what is missing; never overwrites, assesses, verifies or publishes",
    async run(s, a) {
      const dir = arg(a, 0, "dataset folder");
      const ds = loadDataset(dir);
      const editor = await editorId(s.db, editorName(a));
      const dryRun = a.values["dry-run"] === true;
      const report = await transaction(s.db, () => importDataset(s.db, ds, editor, s.environment), { dryRun });
      print(`${dryRun ? "DRY RUN (nothing saved): " : ""}${ds.name}${ds.synthetic ? " [synthetic]" : ""}`);
      table(report.summary());
      const differs = report.rows.filter((r) => r.outcome === "differs");
      if (differs.length) {
        print(`\n${differs.length} record(s) already exist and differ from the file. The database was left as it is:`);
        table(differs.map((d) => ({ kind: d.kind, key: d.key, detail: d.detail })));
      }
      print(dryRun ? "\nEvery constraint was checked. Run again without --dry-run to save." : `\nSaved: ${report.count("created")} created.`);
    },
  },
  "dish list": {
    help: "dish list",
    async run(s) {
      table(await all(s.db, "SELECT slug, name, identity_status AS identity, publication_state AS publication FROM content.dish ORDER BY slug"));
    },
  },
  "variant list": {
    help: "variant list",
    async run(s) {
      table(await all(s.db, `
        SELECT v.slug, v.name, v.identity_status AS identity, v.publication_state AS publication,
               string_agg(c.criterion || ':' || c.result, ' ' ORDER BY c.criterion) AS criteria
          FROM content.variant v LEFT JOIN content.variant_criterion c ON c.variant_id = v.id
         GROUP BY v.id ORDER BY v.slug`));
    },
  },
  "source list": {
    help: "source list [--read-status not_read|extract_only|read_in_full]",
    async run(s, a) {
      table(await all(s.db, `
        SELECT source_key AS key, credibility AS cred, read_status AS read, left(title, 60) AS title,
               CASE WHEN is_synthetic THEN 'synthetic' ELSE '' END AS label
          FROM content.source WHERE ($1::text IS NULL OR read_status = $1) ORDER BY source_key`, [str(a, "read-status") ?? null]));
    },
  },
  "source show": {
    help: "source show <key>",
    async run(s, a) {
      const key = arg(a, 0, "source");
      const src = await one(s.db, "SELECT * FROM content.source WHERE source_key = $1", [key]);
      if (!src) throw new CliError(`no source ${key}`);
      table(Object.entries(src).filter(([, v]) => v !== null).map(([field, value]) => ({ field, value })));
      print("\ncited by:");
      table(await all(s.db, `SELECT c.claim_key AS claim, e.stance, e.locator, left(c.statement, 60) AS statement FROM content.claim_evidence e
                              JOIN content.claim c ON c.id = e.claim_id JOIN content.source x ON x.id = e.source_id WHERE x.source_key = $1 ORDER BY 1`, [key]));
    },
  },
  "source read": {
    help: "source read <key> --status read_in_full|extract_only|not_read [--credibility A|B|C|D] [--url https://...]",
    async run(s, a) {
      const key = arg(a, 0, "source");
      const status = need(a, "status", "the read status");
      const cred = str(a, "credibility");
      const url = str(a, "url");
      const r = await s.db.query(`UPDATE content.source SET read_status = $2, credibility = coalesce($3, credibility), url = coalesce($4, url)
                                  WHERE source_key = $1`, [key, status, cred ?? null, url ?? null]);
      if (r.rowCount === 0) throw new CliError(`no source ${key}`);
      print(`${key}: read status ${status}${cred ? `, credibility ${cred}` : ""}${url ? ", URL recorded" : ""}`);
    },
  },
  "claim list": {
    help: "claim list [--variant <slug>] [--status unassessed|verified|single_source|disputed|unsupported]",
    async run(s, a) {
      table(await all(s.db, `
        SELECT c.claim_key AS key, c.evidence_status AS status, c.public_state AS public, coalesce(v.slug, d.slug, '') AS subject,
               CASE WHEN e.verifies_recipe THEN 'yes' ELSE '' END AS verifies_recipe, left(c.statement, 58) AS statement,
               CASE WHEN c.is_synthetic THEN 'synthetic' ELSE '' END AS label
          FROM content.claim c JOIN content.claim_eligibility e ON e.claim_id = c.id
          LEFT JOIN content.variant v ON v.id = c.variant_id LEFT JOIN content.dish d ON d.id = c.dish_id
         WHERE ($1::text IS NULL OR v.slug = $1) AND ($2::text IS NULL OR c.evidence_status = $2) ORDER BY c.claim_key`,
        [str(a, "variant") ?? null, str(a, "status") ?? null]));
    },
  },
  "claim show": {
    help: "claim show <key>",
    async run(s, a) {
      const key = arg(a, 0, "claim");
      const c = await one(s.db, `SELECT c.claim_key, c.statement, c.kind, c.evidence_status, c.historical_status, c.confidence, c.rationale, c.public_state, c.is_synthetic,
                                        e.evidence_ok, e.verifies_recipe, e.public_ok FROM content.claim c JOIN content.claim_eligibility e ON e.claim_id = c.id WHERE c.claim_key = $1`, [key]);
      if (!c) throw new CliError(`no claim ${key}`);
      table(Object.entries(c).map(([field, value]) => ({ field, value })));
      print("\nevidence:");
      table(await all(s.db, `SELECT x.source_key AS source, x.credibility AS cred, x.read_status AS read, e.stance, g.label AS "group", e.locator
                               FROM content.claim_evidence e JOIN content.source x ON x.id = e.source_id LEFT JOIN content.claim_evidence_group g ON g.id = e.group_id
                              WHERE e.claim_id = (SELECT id FROM content.claim WHERE claim_key = $1) ORDER BY 1`, [key]));
      const problems = await all(s.db, "SELECT code, message FROM content.claim_problem WHERE claim_id = (SELECT id FROM content.claim WHERE claim_key = $1)", [key]);
      if (problems.length) { print("\nproblems:"); table(problems); }
    },
  },
  "claim proposals": {
    help: "claim proposals <dataset folder>        compare the research's proposed statuses with the assessed ones",
    async run(s, a) {
      const ds = loadDataset(arg(a, 0, "dataset folder"));
      const rows = [];
      for (const f of ds.claims) for (const c of f.claims) {
        const db = await one<{ evidence_status: string }>(s.db, "SELECT evidence_status FROM content.claim WHERE claim_key = $1", [c.key]);
        rows.push({ key: c.key, proposed: c.proposedStatus ?? "", assessed: db?.evidence_status ?? "(not imported)", statement: c.statement.slice(0, 60) });
      }
      table(rows);
    },
  },
  "claim assess": {
    help: "claim assess <key> --status <s> --confidence high|medium|low --rationale <text> [--historical <s>]",
    async run(s, a) {
      const key = arg(a, 0, "claim");
      const editor = await editorId(s.db, editorName(a));
      const status = need(a, "status", "the evidence status");
      const rationale = need(a, "rationale", "a written rationale");
      if (rationale.trim().length < 20) throw new CliError("the rationale should explain the judgement (at least 20 characters)");
      const r = await s.db.query(`UPDATE content.claim SET evidence_status = $2, confidence = $3, rationale = $4, historical_status = coalesce($5, historical_status),
                                         assessed_by = $6, assessed_at = now() WHERE claim_key = $1`,
        [key, status, need(a, "confidence", "the confidence"), rationale, str(a, "historical") ?? null, editor]);
      if (r.rowCount === 0) throw new CliError(`no claim ${key}`);
      const p = await all<{ message: string }>(s.db, "SELECT message FROM content.claim_problem WHERE claim_id = (SELECT id FROM content.claim WHERE claim_key = $1)", [key]);
      print(`${key}: assessed as ${status}${p.length ? `\nnot yet usable: ${p.map((x) => x.message).join("; ")}` : ""}`);
    },
  },
  "claim approve": {
    help: "claim approve <key> [--note <label note>] [--with-characteristics]   approve for public display (the database checks the rules)",
    async run(s, a) {
      const key = arg(a, 0, "claim");
      const editor = await editorId(s.db, editorName(a));
      const id = await claimId(s, key);
      await transaction(s.db, async () => {
        await s.db.query("SELECT content.approve_claim_for_publication($1, $2, $3)", [id, editor, str(a, "note") ?? null]);
        if (a.values["with-characteristics"] === true) {
          const chars = await all<{ id: Id }>(s.db, "SELECT id FROM content.variant_characteristic WHERE claim_id = $1 AND public_state = 'not_public' ORDER BY id", [id]);
          for (const c of chars) await s.db.query("SELECT content.approve_characteristic_for_publication($1, $2)", [c.id, editor]);
          print(`${key}: ${chars.length} characteristic(s) approved with it`);
        }
      });
      print(`${key}: approved for public display`);
    },
  },
  "characteristic list": {
    help: "characteristic list [--variant <slug>]",
    async run(s, a) {
      table(await all(s.db, `SELECT vc.id, v.slug AS variant, vc.aspect, vc.value_text AS value, vc.typicality, c.claim_key AS claim, vc.public_state AS public
                               FROM content.variant_characteristic vc JOIN content.variant v ON v.id = vc.variant_id JOIN content.claim c ON c.id = vc.claim_id
                              WHERE ($1::text IS NULL OR v.slug = $1) ORDER BY v.slug, vc.aspect, vc.id`, [str(a, "variant") ?? null]));
    },
  },
  "characteristic approve": {
    help: "characteristic approve <id>",
    async run(s, a) {
      await s.db.query("SELECT content.approve_characteristic_for_publication($1, $2)", [arg(a, 0, "characteristic id"), await editorId(s.db, editorName(a))]);
      print("approved for public display");
    },
  },
  "draft list": {
    help: "draft list",
    async run(s) {
      table(await all(s.db, `
        SELECT r.slug, v.version_no AS version, st.status, CASE WHEN v.locked_at IS NULL THEN '' ELSE 'locked' END AS locked,
               CASE WHEN p.recipe_id IS NULL THEN '' ELSE 'live' END AS site, CASE WHEN r.is_synthetic THEN 'synthetic' ELSE '' END AS label
          FROM content.recipe r JOIN content.recipe_version v ON v.recipe_id = r.id JOIN content.version_state st ON st.version_id = v.id
          LEFT JOIN content.recipe_publication p ON p.recipe_id = r.id AND p.version_id = v.id ORDER BY r.slug, v.version_no`));
    },
  },
  "draft show": {
    help: "draft show <slug> [--version n]",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"), str(a, "version"));
      const head = await one(s.db, `SELECT rv.title, rv.yield_servings, rv.total_min, rv.difficulty, st.status, rv.locked_at FROM content.recipe_version rv
                                     JOIN content.version_state st ON st.version_id = rv.id WHERE rv.id = $1`, [v.version]);
      print(`${head?.title} (version ${v.version_no}${v.is_synthetic ? ", SYNTHETIC" : ""}) · ${head?.status} · serves ${head?.yield_servings} · ${head?.total_min} min · ${head?.difficulty}`);
      table(await all(s.db, `SELECT g.name AS "group", coalesce(ri.quantity_min::text, ri.qualitative_amount, '') || coalesce(' ' || ri.unit_code, '') AS amount,
                                    i.canonical_name || coalesce(' · ' || f.label, '') AS ingredient, coalesce(ri.prep_detail, '') AS preparation,
                                    CASE WHEN ri.is_optional THEN 'optional' ELSE '' END AS optional
                               FROM content.recipe_ingredient ri JOIN content.ingredient_group g ON g.id = ri.group_id JOIN content.ingredient i ON i.id = ri.ingredient_id
                               LEFT JOIN content.ingredient_form f ON f.id = ri.form_id WHERE ri.version_id = $1 ORDER BY g.position, ri.position`, [v.version]));
      table(await all(s.db, `SELECT position AS step, left(instruction, 90) AS instruction, coalesce(timer_label || ' (' || timer_seconds / 60 || ' min)', '') AS timer
                               FROM content.recipe_step WHERE version_id = $1 ORDER BY position`, [v.version]));
      table(await all(s.db, `SELECT c.claim_key AS claim, rc.reliance, c.evidence_status AS status, CASE WHEN e.verifies_recipe THEN 'yes' ELSE 'no' END AS verifies_recipe
                               FROM content.recipe_version_claim rc JOIN content.claim c ON c.id = rc.claim_id JOIN content.claim_eligibility e ON e.claim_id = c.id
                              WHERE rc.version_id = $1 ORDER BY 1`, [v.version]));
    },
  },
  "draft check": {
    help: "draft check <slug> [--version n]          what still stops locking, verification or publication",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"), str(a, "version"));
      const problems = await all(s.db, "SELECT code, message FROM content.validate_version($1)", [v.version]);
      print(problems.length ? "before it can be locked:" : "nothing stops locking");
      if (problems.length) table(problems);
      const claims = await one<{ p: string | null }>(s.db, "SELECT content.version_claim_problems($1) AS p", [v.version]);
      print(claims?.p ? `before Source verified: ${claims.p}` : "its claims meet the evidence rules for Source verified");
    },
  },
  lock: {
    help: "lock <slug> [--version n]                 lock a draft so it can be verified (it can no longer be edited)",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"), str(a, "version"));
      await s.db.query("SELECT content.lock_version($1, $2)", [v.version, await editorId(s.db, editorName(a))]);
      print(`locked version ${v.version_no}`);
    },
  },
  verify: {
    help: "verify <slug> --step source_verified|editorial_reviewed|kitchen_tested --outcome passed|revoked --note <text> [--checklist file] [--kitchen-log file] [--self-review]",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"), str(a, "version"));
      const checklist = str(a, "checklist") ? JSON.stringify(readJsonFile(str(a, "checklist")!)) : null;
      const kitchen = str(a, "kitchen-log") ? JSON.stringify(readJsonFile(str(a, "kitchen-log")!)) : null;
      await s.db.query("SELECT content.record_verification($1, $2, $3, $4, $5, $6::jsonb, $7::jsonb, $8)",
        [v.version, need(a, "step", "the step"), need(a, "outcome", "the outcome"), await editorId(s.db, editorName(a)), need(a, "note", "a note"),
          checklist, kitchen, a.values["self-review"] === true]);
      const st = await one<{ status: string }>(s.db, "SELECT content.version_status($1) AS status", [v.version]);
      print(`recorded; status is now ${st?.status}`);
    },
  },
  publish: {
    help: "publish <slug> --reason <text> [--with-parents] --yes",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"), str(a, "version"));
      confirm(a, "Publishing");
      await transaction(s.db, async () => {
        await s.db.query("SELECT content.publish_recipe_version($1, $2, $3, $4)",
          [v.version, await editorId(s.db, editorName(a)), need(a, "reason", "a reason"), a.values["with-parents"] === true]);
      });
      print(`version ${v.version_no} is live${v.is_synthetic ? " (synthetic: development and test databases only, always labelled)" : ""}`);
    },
  },
  withdraw: {
    help: "withdraw <slug> --reason <text> [--with-variant] --yes",
    async run(s, a) {
      const v = await versionOf(s, arg(a, 0, "recipe"));
      confirm(a, "Withdrawing");
      await transaction(s.db, async () => {
        await s.db.query("SELECT content.withdraw_recipe($1, $2, $3, $4)",
          [v.recipe, await editorId(s.db, editorName(a)), need(a, "reason", "a reason"), a.values["with-variant"] === true]);
      });
      print("withdrawn");
    },
  },
};
