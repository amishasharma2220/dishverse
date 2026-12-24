# Phase 2.6B database design files

These are the approved Phase 2.6B design files, kept as a record. Since Phase 2.7 the executable
migrations in [`drizzle/`](../../../drizzle) and the tests in [`db/`](../../../db) are the source of
truth; see [MIGRATIONS.md](MIGRATIONS.md). The design runner below still works on its own, with the
same safety guard.

| File | Purpose |
|---|---|
| `00_bootstrap.sql` | Roles and the `ext` extension schema (run by the database administrator) |
| `01_schema.sql` to `03_ingredients_recipes.sql` | Tables, keys, checks and indexes |
| `04_rules.sql` | Derived state, triggers and controlled operations |
| `05_views.sql` | Allergen and diet views, public views, search and comparison |
| `06_privileges.sql` | Grants, column grants, SECURITY DEFINER review, search paths |
| `07_fixtures.sql` | Synthetic fixtures only (example.org sources, invented quantities) |
| `08_tests.sql`, `09_concurrency.sh` | 154 regression checks and 5 concurrency checks |
| `run_all.sh` | Rebuilds a test database and runs everything |
| `drizzle-schema.ts` | Proposed Drizzle schema for all 51 tables |
| `schema-signature.txt` | Structural snapshot used for the drift check |
| `test-results.txt`, `search_examples.txt` | Recorded output of the last run |

## The test runner is destructive

`run_all.sh` drops and recreates its database and the `dv_*` roles. It refuses to run unless
all of these hold:

- `DISHVERSE_DISPOSABLE_TEST_DB=yes` is set;
- `DATABASE_URL` is not set;
- the host is a local socket or loopback address (never Neon, shared or production servers);
- the database name looks like `dv_*test*`;
- the database is new or carries the runner's own marker comment;
- the server holds no other database.

```sh
DISHVERSE_DISPOSABLE_TEST_DB=yes PGHOST=/tmp/pgscratch PGPORT=55432 PGUSER=dv bash run_all.sh
```
