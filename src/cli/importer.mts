// Imports a structured dataset. It creates what is missing and never overwrites: a record that
// already exists is compared with the file and reported as "same" or "differs", because editors
// change records after import (reading a source, assessing a claim) and those changes win.
// Recipes are created as unlocked Draft version 1 and never touched again by an import.
// Nothing here assesses a claim, verifies, approves or publishes.
import { CliError, one, type Db, type Id } from "./db.mts";
import type { Dataset, RecipeData } from "./datasets.mts";

export type Outcome = "created" | "same" | "differs";
export interface ReportRow { kind: string; key: string; outcome: Outcome; detail?: string }

export class Report {
  rows: ReportRow[] = [];
  add(kind: string, key: string, outcome: Outcome, detail?: string) {
    this.rows.push({ kind, key, outcome, detail });
  }
  count(outcome: Outcome) {
    return this.rows.filter((r) => r.outcome === outcome).length;
  }
  summary(): { kind: string; created: number; same: number; differs: number }[] {
    const by = new Map<string, { kind: string; created: number; same: number; differs: number }>();
    for (const r of this.rows) {
      const s = by.get(r.kind) ?? { kind: r.kind, created: 0, same: 0, differs: 0 };
      s[r.outcome]++;
      by.set(r.kind, s);
    }
    return [...by.values()];
  }
}

type Values = Record<string, unknown>;

function norm(v: unknown): string {
  if (v === null || v === undefined) return "";
  if (v instanceof Date) return v.toISOString().slice(0, 10);
  if (typeof v === "number") return String(v);
  if (typeof v === "string" && /^-?\d+(\.\d+)?$/.test(v)) return String(Number(v));
  return String(v);
}

// Table and column names below are constants in this file, never user input.
async function ensure(db: Db, report: Report, kind: string, label: string, table: string, key: Values, values: Values = {}, hasId = true): Promise<Id> {
  const keyCols = Object.keys(key);
  const valCols = Object.keys(values);
  const where = keyCols.map((c, i) => `${c} IS NOT DISTINCT FROM $${i + 1}`).join(" AND ");
  const select = [hasId ? "id" : "NULL AS id", ...valCols].join(", ");
  const found = await one<Values>(db, `SELECT ${select} FROM content.${table} WHERE ${where} LIMIT 1`, keyCols.map((c) => key[c]));
  if (found) {
    const diffs = valCols.filter((c) => norm(found[c]) !== norm(values[c]));
    report.add(kind, label, diffs.length ? "differs" : "same",
      diffs.length ? diffs.map((c) => `${c}: database has "${norm(found[c])}", file has "${norm(values[c])}"`).join("; ") : undefined);
    return found.id as Id;
  }
  const cols = [...keyCols, ...valCols];
  const params = cols.map((c) => (c in key ? key[c] : values[c]));
  const row = await one<{ id: Id }>(db,
    `INSERT INTO content.${table} (${cols.join(", ")}) VALUES (${cols.map((_, i) => `$${i + 1}`).join(", ")})${hasId ? " RETURNING id" : ""}`, params);
  report.add(kind, label, "created");
  return (row?.id ?? "") as Id;
}

class Lookup {
  private cache = new Map<string, Id>();
  private db: Db;
  constructor(db: Db) {
    this.db = db;
  }
  async get(table: string, col: string, value: string, what: string): Promise<Id> {
    const k = `${table}.${col}=${value}`;
    const hit = this.cache.get(k);
    if (hit) return hit;
    const row = await one<{ id: Id }>(this.db, `SELECT id FROM content.${table} WHERE ${col} = $1`, [value]);
    if (!row) throw new CliError(`${what} "${value}" does not exist (import the dataset that defines it first)`);
    this.cache.set(k, row.id);
    return row.id;
  }
  async optional(table: string, col: string, value: string | undefined, what: string): Promise<Id | null> {
    return value === undefined ? null : this.get(table, col, value, what);
  }
  async form(ingredient: Id, slug: string | undefined, ingredientSlug: string): Promise<Id | null> {
    if (slug === undefined) return null;
    const row = await one<{ id: Id }>(this.db, "SELECT id FROM content.ingredient_form WHERE ingredient_id = $1 AND slug = $2", [ingredient, slug]);
    if (!row) throw new CliError(`ingredient "${ingredientSlug}" has no form "${slug}"`);
    return row.id;
  }
}

export async function importDataset(db: Db, ds: Dataset, editor: Id, environment: string): Promise<Report> {
  if (ds.synthetic && environment === "production") {
    throw new CliError("this is a production database: synthetic datasets are never imported here");
  }
  await db.query("SELECT pg_advisory_xact_lock(hashtext('dishverse-import'))");
  const r = new Report();
  const L = new Lookup(db);
  const synthetic = ds.synthetic;

  for (const v of ds.vocabulary) {
    for (const u of v.units) await ensure(db, r, "unit", u.code, "unit", { code: u.code }, { label: u.label, dimension: u.dimension, to_base: u.toBase ?? null, base_is_estimate: false }, false);
    for (const l of v.licences) {
      await ensure(db, r, "licence", l.code, "licence", { code: l.code }, {
        label: l.label, url: l.url ?? null, allows_commercial: l.allowsCommercial, requires_attribution: l.requiresAttribution,
        allows_derivatives: l.allowsDerivatives, share_alike: l.shareAlike,
      }, false);
    }
    for (const p of v.preparationStates) await ensure(db, r, "preparation state", p.slug, "preparation_state", { slug: p.slug }, { label: p.label });
    for (const t of v.techniques) await ensure(db, r, "technique", t.slug, "technique", { slug: t.slug }, { label: t.label });
    for (const e of v.equipment) await ensure(db, r, "equipment", e.slug, "equipment", { slug: e.slug }, { label: e.label });
  }

  for (const f of ds.ingredients) {
    for (const a of f.allergens) await ensure(db, r, "allergen", a.code, "allergen", { code: a.code }, { label: a.label }, false);
  }

  for (const d of ds.dishes) {
    const dish = await ensure(db, r, "dish", d.dish.slug, "dish", { slug: d.dish.slug }, { name: d.dish.name, identity_status: d.dish.identityStatus });
    if (d.family) {
      const fam = await ensure(db, r, "dish family", d.family.slug, "dish_family", { slug: d.family.slug }, { name: d.family.name, is_neutral_grouping: d.family.isNeutralGrouping });
      await ensure(db, r, "dish family member", `${d.family.slug}/${d.dish.slug}`, "dish_family_member", { family_id: fam, dish_id: dish }, {}, false);
    }
    for (const n of d.dish.names) await ensure(db, r, "name", `${d.dish.slug}: ${n.name}`, "culinary_name", { dish_id: dish, name: n.name, language: n.language }, { script: n.script, kind: n.kind });
    for (const v of d.variants) {
      const variant = await ensure(db, r, "variant", v.slug, "variant", { dish_id: dish, slug: v.slug }, { name: v.name, identity_status: v.identityStatus });
      for (const c of v.criteria) {
        await ensure(db, r, "variant criterion", `${v.slug} #${c.criterion}`, "variant_criterion", { variant_id: variant, criterion: c.criterion },
          { result: c.result, rationale: c.rationale, assessed_by: editor }, false);
      }
      for (const n of v.names) await ensure(db, r, "name", `${v.slug}: ${n.name}`, "culinary_name", { variant_id: variant, name: n.name, language: n.language }, { script: n.script, kind: n.kind });
    }
    for (const b of d.broaderLabels) {
      const label = await ensure(db, r, "broader label", b.name, "broader_label", { dish_id: dish, name: b.name }, { note: b.note });
      for (const v of b.variants) {
        const variant = await L.get("variant", "slug", v, "variant");
        await ensure(db, r, "broader label member", `${b.name}/${v}`, "broader_label_member", { label_id: label, variant_id: variant }, {}, false);
      }
    }
  }

  for (const f of ds.places) {
    for (const p of f.places) {
      await ensure(db, r, "place", p.slug, "place", { slug: p.slug }, {
        name: p.name, kind: p.kind, is_historical: p.isHistorical, lat: p.lat ?? null, lng: p.lng ?? null,
        valid_from_year: p.validFromYear ?? null, valid_to_year: p.validToYear ?? null, note: p.note ?? null,
      });
    }
    for (const k of f.links) {
      const from = await L.get("place", "slug", k.from, "place");
      const to = await L.get("place", "slug", k.to, "place");
      await ensure(db, r, "place link", `${k.from} ${k.type} ${k.to}`, "place_link", { from_place_id: from, to_place_id: to, link_type: k.type });
    }
    for (const c of f.communities) await ensure(db, r, "community", c.slug, "community", { slug: c.slug }, { name: c.name });
  }

  for (const f of ds.sources) {
    for (const s of f.sources) {
      await ensure(db, r, "source", s.key, "source", { source_key: s.key }, {
        source_type: s.type, title: s.title, author: s.author ?? null, publisher: s.publisher ?? null, url: s.url ?? null, archive_ref: s.archiveRef ?? null,
        published_on: s.publishedOn ?? null, published_precision: s.publishedPrecision, credibility: s.credibility, licence_code: s.licence,
        permitted_use: s.permittedUse, read_status: s.readStatus, note: s.note ?? null, is_synthetic: synthetic,
      });
    }
  }

  for (const f of ds.claims) {
    const groups = new Map(f.groups.map((g) => [g.key, g]));
    for (const c of f.claims) {
      const claim = await ensure(db, r, "claim", c.key, "claim", { claim_key: c.key }, {
        statement: c.statement, kind: c.kind,
        dish_id: await L.optional("dish", "slug", c.dish, "dish"), variant_id: await L.optional("variant", "slug", c.variant, "variant"),
        community_id: await L.optional("community", "slug", c.community, "community"), place_id: await L.optional("place", "slug", c.place, "place"),
        ingredient_id: await L.optional("ingredient", "slug", c.ingredient, "ingredient"), is_synthetic: synthetic,
      });
      for (const e of c.evidence) {
        let group: Id | null = null;
        if (e.group) {
          const g = groups.get(e.group);
          if (!g) throw new CliError(`claim ${c.key}: evidence group "${e.group}" is not defined in the file's groups`);
          group = await ensure(db, r, "evidence group", `${c.key}: ${g.label}`, "claim_evidence_group", { claim_id: claim, label: g.label }, { rationale: g.rationale });
        }
        const source = await L.get("source", "source_key", e.source, "source");
        await ensure(db, r, "evidence", `${c.key} ${e.stance} ${e.source}`, "claim_evidence", { claim_id: claim, source_id: source },
          { stance: e.stance, group_id: group, locator: e.locator ?? null, paraphrase: e.paraphrase ?? null });
      }
    }
  }

  for (const f of ds.places) {
    for (const a of f.associations) {
      const variant = await L.get("variant", "slug", a.variant, "variant");
      const place = await L.optional("place", "slug", a.place, "place");
      const community = await L.optional("community", "slug", a.community, "community");
      const claim = await L.get("claim", "claim_key", a.claim, "claim");
      await ensure(db, r, "association", `${a.variant} ${a.role} ${a.place ?? a.community} (${a.claim})`, "culinary_association",
        { variant_id: variant, place_id: place, community_id: community, role: a.role, claim_id: claim });
    }
  }

  for (const f of ds.ingredients) {
    for (const i of f.ingredients) {
      const ing = await ensure(db, r, "ingredient", i.slug, "ingredient", { slug: i.slug }, {
        canonical_name: i.name, kind: i.kind, composition_declared: i.compositionDeclared ?? false, animal_origin: i.animalOrigin,
        allergen_profile: i.allergenProfile, description: i.note ?? null,
      });
      for (const fm of i.forms) await ensure(db, r, "ingredient form", `${i.slug}/${fm.slug}`, "ingredient_form", { ingredient_id: ing, slug: fm.slug }, { label: fm.label });
      for (const a of i.aliases ?? []) {
        await ensure(db, r, "ingredient alias", `${i.slug}: ${a.alias}`, "ingredient_alias", { ingredient_id: ing, alias: a.alias, language: a.language },
          { script: a.script, is_ambiguous: Boolean(a.ambiguityNote), ambiguity_note: a.ambiguityNote ?? null });
      }
      for (const a of i.allergens ?? []) {
        await ensure(db, r, "ingredient allergen", `${i.slug}: ${a.allergen}`, "ingredient_allergen", { ingredient_id: ing, form_id: null, allergen_code: a.allergen },
          { status: a.status, basis: a.basis });
      }
    }
    for (const i of f.ingredients) {
      for (const c of i.components ?? []) {
        await ensure(db, r, "ingredient component", `${i.slug} has ${c}`, "ingredient_component",
          { composite_id: await L.get("ingredient", "slug", i.slug, "ingredient"), component_id: await L.get("ingredient", "slug", c, "ingredient") }, {}, false);
      }
    }
    for (const a of f.formAllergens) {
      const ing = await L.get("ingredient", "slug", a.ingredient, "ingredient");
      await ensure(db, r, "ingredient allergen", `${a.ingredient}/${a.form}: ${a.allergen}`, "ingredient_allergen",
        { ingredient_id: ing, form_id: await L.form(ing, a.form, a.ingredient), allergen_code: a.allergen }, { status: a.status, basis: a.basis });
    }
    for (const x of f.relations) {
      const a = await L.get("ingredient", "slug", x.a, "ingredient");
      const b = await L.get("ingredient", "slug", x.b, "ingredient");
      const [lo, hi] = BigInt(a) < BigInt(b) ? [a, b] : [b, a];
      await ensure(db, r, "ingredient relation", `${x.a} ${x.relation} ${x.b}`, "ingredient_relation", { ingredient_a: lo, ingredient_b: hi, relation: x.relation }, { note: x.note }, false);
    }
  }

  for (const f of ds.characteristics) {
    for (const c of f.characteristics) {
      await ensure(db, r, "characteristic", `${c.variant} ${c.aspect}: ${c.value}`, "variant_characteristic",
        { variant_id: await L.get("variant", "slug", c.variant, "variant"), aspect: c.aspect, value_text: c.value },
        { ingredient_id: await L.optional("ingredient", "slug", c.ingredient, "ingredient"), typicality: c.typicality, claim_id: await L.get("claim", "claim_key", c.claim, "claim") });
    }
  }

  for (const recipe of ds.recipes) await importRecipe(db, r, L, recipe, synthetic);
  return r;
}

async function importRecipe(db: Db, r: Report, L: Lookup, x: RecipeData, synthetic: boolean) {
  const existing = await one<{ id: Id; is_synthetic: boolean }>(db, "SELECT id, is_synthetic FROM content.recipe WHERE slug = $1", [x.slug]);
  if (existing) {
    r.add("recipe", x.slug, existing.is_synthetic === synthetic ? "same" : "differs",
      existing.is_synthetic === synthetic ? "already imported; an import never changes a recipe" : "exists with a different synthetic label");
    return;
  }
  const variant = x.variant ? await one<{ id: Id; dish_id: Id }>(db, "SELECT id, dish_id FROM content.variant WHERE slug = $1", [x.variant]) : undefined;
  if (x.variant && !variant) throw new CliError(`recipe ${x.slug}: variant "${x.variant}" does not exist`);
  const dish = variant ? variant.dish_id : await L.get("dish", "slug", x.dish!, "dish");
  const recipe = (await one<{ id: Id }>(db, "INSERT INTO content.recipe(slug, dish_id, variant_id, is_synthetic) VALUES ($1, $2, $3, $4) RETURNING id",
    [x.slug, dish, variant?.id ?? null, synthetic]))!.id;
  const version = (await one<{ id: Id }>(db, `
    INSERT INTO content.recipe_version(recipe_id, version_no, title, intro, yield_servings, active_min, cooking_min, marinating_min, resting_min, total_min,
      steps_overlap_note, difficulty, scale_min, scale_max, scale_note, food_safety_note)
    VALUES ($1, 1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15) RETURNING id`,
    [recipe, x.title, x.intro ?? null, x.yieldServings, x.activeMin, x.cookingMin, x.marinatingMin ?? 0, x.restingMin ?? 0, x.totalMin,
      x.stepsOverlapNote ?? null, x.difficulty, x.scaleMin, x.scaleMax, x.scaleNote ?? null, x.foodSafetyNote ?? null]))!.id;
  let gpos = 0;
  for (const g of x.groups) {
    const group = (await one<{ id: Id }>(db, "INSERT INTO content.ingredient_group(version_id, position, name) VALUES ($1, $2, $3) RETURNING id", [version, ++gpos, g.name]))!.id;
    let lpos = 0;
    for (const l of g.lines) {
      const ing = await L.get("ingredient", "slug", l.ingredient, "ingredient");
      await db.query(`
        INSERT INTO content.recipe_ingredient(version_id, group_id, position, ingredient_id, form_id, prep_state_id, prep_detail, quantity_min, quantity_max,
          unit_code, qualitative_amount, is_optional, alternative_set, line_role, note)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15)`,
        [version, group, ++lpos, ing, await L.form(ing, l.form, l.ingredient), await L.optional("preparation_state", "slug", l.prep, "preparation state"),
          l.detail ?? null, l.qty ?? null, l.qtyMax ?? null, l.unit ?? null, l.qual ?? null, l.optional ?? false, l.alt ?? null, l.role ?? "eaten", l.note ?? null]);
    }
  }
  let spos = 0;
  for (const s of x.steps) {
    const step = (await one<{ id: Id }>(db, "INSERT INTO content.recipe_step(version_id, position, instruction, timer_seconds, timer_label) VALUES ($1, $2, $3, $4, $5) RETURNING id",
      [version, ++spos, s.instruction, s.timerMinutes ? Math.round(s.timerMinutes * 60) : null, s.timerLabel ?? null]))!.id;
    for (const t of s.techniques) {
      await db.query("INSERT INTO content.recipe_step_technique(step_id, technique_id) VALUES ($1, $2)", [step, await L.get("technique", "slug", t, "technique")]);
    }
  }
  for (const e of x.equipment) {
    await db.query("INSERT INTO content.recipe_version_equipment(version_id, equipment_id, note) VALUES ($1, $2, $3)", [version, await L.get("equipment", "slug", e.equipment, "equipment"), e.note ?? null]);
  }
  for (const c of x.claims) {
    await db.query("INSERT INTO content.recipe_version_claim(version_id, claim_id, reliance) VALUES ($1, $2, $3)", [version, await L.get("claim", "claim_key", c.claim, "claim"), c.reliance]);
  }
  r.add("recipe", x.slug, "created", `Draft version 1${synthetic ? " (synthetic)" : ""}, not locked`);
}
