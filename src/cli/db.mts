// Database access for the editorial command line. Connects only with DATABASE_URL_EDITOR and
// refuses any role that is not a plain editor (no owner, superuser or web-reader membership).
import pg from "pg";

export class CliError extends Error {}

// Read DATE columns as plain "YYYY-MM-DD" text: turning them into JavaScript dates shifts them by the
// local time zone, which would make a correct date look one day off.
pg.types.setTypeParser(1082, (v: string) => v);

export type Db = pg.Client;

export interface Session {
  db: Db;
  role: string;
  environment: string;
}

// node-postgres returns bigint as a string; ids stay strings throughout the CLI.
export type Id = string;

function hide(message: string, url: string): string {
  return message.split(url).join("[DATABASE_URL_EDITOR]");
}

export async function connect(env: NodeJS.ProcessEnv = process.env): Promise<Session> {
  const url = env.DATABASE_URL_EDITOR;
  if (!url) throw new CliError("DATABASE_URL_EDITOR is not set. Add it to .env.local (see .env.example).");
  if (!/^postgres(ql)?:\/\//.test(url)) throw new CliError("DATABASE_URL_EDITOR must be a postgres:// or postgresql:// connection string.");
  if (env.DATABASE_URL_MIGRATOR && env.DATABASE_URL_MIGRATOR === url) {
    throw new CliError("DATABASE_URL_EDITOR is the migration connection. The editorial tools must use the dv_editor_cli login.");
  }
  const db = new pg.Client({ connectionString: url, application_name: "dishverse-editor-cli" });
  try {
    await db.connect();
  } catch (e) {
    throw new CliError(`could not connect: ${hide((e as Error).message, url)}`);
  }
  let row: { role: string; superuser: boolean; editor: boolean; owner: boolean; web: boolean };
  try {
    const r = await db.query(`
      SELECT current_user AS role,
             (SELECT rolsuper FROM pg_roles WHERE rolname = current_user) AS superuser,
             pg_has_role(current_user, 'dv_editor', 'MEMBER') AS editor,
             pg_has_role(current_user, 'dv_owner', 'MEMBER') AS owner,
             pg_has_role(current_user, 'dv_web_reader', 'MEMBER') AS web`);
    row = r.rows[0];
  } catch (e) {
    await db.end();
    throw new CliError(`this database is not set up for Dishverse (${(e as Error).message}). Run the bootstrap and migrations first.`);
  }
  if (row.superuser || row.owner || row.web || !row.editor) {
    await db.end();
    throw new CliError(
      `refusing to work as "${row.role}": the editorial tools run only as an editor login (member of dv_editor, ` +
        `not of dv_owner or dv_web_reader, and not a superuser).`,
    );
  }
  const envRow = await db.query("SELECT coalesce((SELECT environment FROM content.deployment_environment), 'production') AS environment");
  const environment: string = envRow.rows[0].environment;
  await db.query("SET statement_timeout = '60s'");
  return { db, role: row.role, environment };
}

// Runs fn in one transaction. A dry run checks every constraint (deferred ones included), then rolls back.
export async function transaction<T>(db: Db, fn: () => Promise<T>, opts: { dryRun?: boolean } = {}): Promise<T> {
  await db.query("BEGIN");
  try {
    const result = await fn();
    if (opts.dryRun) {
      await db.query("SET CONSTRAINTS ALL IMMEDIATE");
      await db.query("ROLLBACK");
    } else {
      await db.query("COMMIT");
    }
    return result;
  } catch (e) {
    await db.query("ROLLBACK").catch(() => undefined);
    throw e;
  }
}

export async function one<T = Record<string, unknown>>(db: Db, sql: string, params: unknown[] = []): Promise<T | undefined> {
  const r = await db.query(sql, params);
  return r.rows[0] as T | undefined;
}

export async function all<T = Record<string, unknown>>(db: Db, sql: string, params: unknown[] = []): Promise<T[]> {
  const r = await db.query(sql, params);
  return r.rows as T[];
}

export async function editorId(db: Db, name: string | undefined): Promise<Id> {
  if (!name) throw new CliError("name the editor doing this with --editor (or set DISHVERSE_EDITOR).");
  const row = await one<{ id: Id }>(db, "SELECT id FROM content.editor WHERE display_name = $1", [name]);
  if (!row) throw new CliError(`no editor called "${name}". Add one with: dv editor add "${name}"`);
  return row.id;
}
