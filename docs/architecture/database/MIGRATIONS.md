# Dishverse migrations: who owns what (Phase 2.6B design)

Every database object has exactly one owner in the code base. Nothing is defined twice.

## Owned by `src/db/schema.ts` (generated with `drizzle-kit generate`)

(Until 24 December 2026 this was `drizzle-schema.ts` in this folder, now kept only as a historical design file.)

- All 51 tables in the `content` and `audit` schemas, and the schemas themselves
- Columns, types, nullability, defaults, identity columns and generated columns
- Primary keys, unique constraints, foreign keys (except the one below), check constraints
- Plain and expression indexes on tables

## Owned by custom SQL migrations (`drizzle-kit generate --custom`, hand-written)

| Order | Migration | Contents | Why not Drizzle |
|---|---|---|---|
| 0 | `0000_bootstrap` (run by the database administrator) | roles, `ext` schema, `pg_trgm` and `unaccent` in `ext`, revoke CREATE on `public` | roles and extensions are outside the schema model |
| 1 | `0001_helpers` | `content.slug_ok`, `content.search_key`, `content.checklist_complete`, `content.kitchen_log_complete` | functions; they must exist before the tables whose checks and generated columns call them |
| 2 | Drizzle-generated tables | everything listed above | |
| 3 | `0003_custom_constraints` | `claim_evidence (group_id, claim_id)` foreign key with `ON DELETE SET NULL (group_id)` | Drizzle cannot express a column list on SET NULL |
| 4 | `0004_rules` | `04_rules.sql`: derived-state views, triggers, controlled operations, constraint triggers | functions, triggers and views |
| 5 | `0005_views` | `05_views.sql`: allergen and diet views, `pub` views, `pub.search_entry` materialized view and its indexes, `pub` functions | views and materialized views are not generated (Drizzle `.existing()` views are ignored by drizzle-kit) |
| 6 | `0006_privileges` | `06_privileges.sql`: grants, column grants, SECURITY DEFINER, search paths, default privileges | privileges are outside the schema model; re-run at the end of every later migration |

The `pub` views are declared in TypeScript with `pgView(...).existing()` only for typed queries in the
application. drizzle-kit ignores them, so they never appear in generated migrations.

## Changing a view or function later

A table change that a view depends on needs the view dropped and recreated in the same custom
migration, in dependency order. The order is recorded in the migration file itself.

## Preventing drift (CI, on a disposable database)

1. Apply every migration in order to an empty PostgreSQL 16 database.
2. Run `drizzle-kit generate`. It must report "No schema changes". Any output means the TypeScript
   schema and the migrations disagree.
3. Compare a structural signature of the database with the committed snapshot
   (`schema-signature.txt`: columns, constraints and indexes, ignoring names). A difference fails CI.
4. Run `run_all.sh` (regression and concurrency tests). Any failure exits non-zero.
5. Name every composite foreign key explicitly. Automatic names longer than 63 characters are
   truncated by PostgreSQL and then look like drift.

Checked in Phase 2.6B with drizzle-orm 0.45.4 and drizzle-kit 0.31.11 in a throwaway sandbox
(not the Dishverse repository):

- the schema type-checks under `strict`;
- the generated SQL applies cleanly;
- its signature matches the SQL design except for the one custom foreign key above;
- a second `generate` reports no changes.
