# Dishverse migrations: who owns what

Every database object has exactly one owner in the code base. Nothing is defined twice.

Since Phase 2.7 (24 December 2026) the executable migrations in [`drizzle/`](../../../drizzle) are the
source of truth. The SQL files in this folder are the approved Phase 2.6B design record: they are
kept unchanged for reference, and the migrations were checked to build exactly the same database
(identical catalog signature) before the Phase 2.7 rules were added.

## Owned by `src/db/schema.ts` (generated with `npm run db:generate`)

- All 52 tables in the `content` and `audit` schemas (51 from Phase 2.6B, plus `content.deployment_environment`)
- Columns, types, nullability, defaults, identity columns and generated columns
- Primary keys, unique constraints, foreign keys (except the one below), check constraints
- Plain and expression indexes on tables

## Owned by custom SQL migrations (`drizzle-kit generate --custom`, hand-written)

| Step | File | Contents | Why not Drizzle |
|---|---|---|---|
| before | [`db/bootstrap.sql`](../../../db/bootstrap.sql) (database administrator, once) | group roles `dv_owner`, `dv_editor`, `dv_web_reader`; login roles `dv_migrator`, `dv_editor_cli`, `dv_web`; `ext` schema with `pg_trgm` and `unaccent`; no CREATE on `public` | roles and extensions are outside the schema model |
| 0000 | `0000_helpers.sql` | the `content` and `audit` schemas; `slug_ok`, `search_key`, `checklist_complete`, `kitchen_log_complete` | functions that table checks and generated columns call, so they come first |
| 0001 | `0001_tables.sql` (generated) | the 51 Phase 2.6B tables | |
| 0002 | `0002_custom_constraints.sql` | `claim_evidence (group_id, claim_id)` foreign key with `ON DELETE SET NULL (group_id)` | Drizzle cannot express a column list on SET NULL |
| 0003 | `0003_rules.sql` | derived state, triggers, controlled operations (from `04_rules.sql`) | functions, triggers and views |
| 0004 | `0004_views.sql` | the `pub` schema, allergen and diet views, public views, search index and functions (from `05_views.sql`) | views are not generated |
| 0005 | `0005_privileges.sql` | grants, column grants, SECURITY DEFINER, search paths, default privileges (from `06_privileges.sql`) | privileges are outside the schema model |
| 0006 | `0006_synthetic_and_automatic.sql` (generated) | `is_synthetic` on recipe, claim and source; `is_automatic` and a nullable editor on verification and publication events; `deployment_environment` | |
| 0007 | `0007_evidence_rules.sql` | the Phase 2.7 rules (D-058 to D-062): strict two sources, revoke and withdraw on evidence change, cultural review per variant, synthetic separation, fixed recipe associations | functions, triggers and views |
| 0008 | `0008_privileges_after_evidence_rules.sql` | the privilege rules again, for the new objects | re-run after every migration that adds objects |

Migration files are never edited once they are committed: a change is a new migration.

## Roles

| Login role | Member of | Used by | Connection |
|---|---|---|---|
| `dv_migrator` | `dv_owner` (and acts as it, so every object is owned by `dv_owner`) | `npm run db:migrate`, CI | direct, never pooled; never in the web app |
| `dv_editor_cli` | `dv_editor` | the editorial command line (`npm run dv`, `DATABASE_URL_EDITOR`) | direct |
| `dv_web` | `dv_web_reader` | the website (`DATABASE_URL_WEB`) | pooled |

The administrator sets each password with psql's `\password` command. Passwords never appear in
the repository, in URLs written to logs, or in the browser bundle.

## Setting the deployment environment

`content.deployment_environment` holds one row that only the owner can write. With no row the
database counts as production. Synthetic content can be published only where it says
`development` or `test`. Production is one way, and a database that already serves real recipes
cannot be switched away from production.

```sql
-- as dv_migrator, once per database
INSERT INTO content.deployment_environment(environment, note) VALUES ('development', 'Neon development branch');
```

## Changing a view or function later

A table change that a view depends on needs the view dropped and recreated in the same custom
migration, in dependency order. New view columns go at the end (`CREATE OR REPLACE VIEW` allows only
that). `CREATE OR REPLACE FUNCTION` resets SECURITY DEFINER and search paths, so a privileges
migration always follows.

## Preventing drift (`npm run db:test`, also in CI)

On a disposable PostgreSQL 16 database the runner:

1. bootstraps the roles and applies every migration with `drizzle-kit migrate` as `dv_migrator`;
2. sets the environment to `test` and loads the synthetic fixtures;
3. runs `drizzle-kit generate` against the committed migrations: it must report no schema changes;
4. runs `drizzle-kit check` on the migration journal;
5. compares the catalog signature ([`db/schema-signature.sql`](../../../db/schema-signature.sql): columns,
   constraints, indexes, function and view bodies, triggers and schema owners) with
   [`db/schema-signature.txt`](../../../db/schema-signature.txt);
6. runs the regression suite and the concurrency races.

Any difference or failure exits non-zero. After a deliberate, reviewed change, accept the new
signature with `DISHVERSE_ACCEPT_SIGNATURE=yes npm run db:test`, which prints the changed lines,
and commit the signature with the migration.

Name every composite foreign key explicitly. Automatic names longer than 63 characters are
truncated by PostgreSQL and then look like drift.
