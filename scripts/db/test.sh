#!/usr/bin/env bash
# Builds a throwaway PostgreSQL 16 database THROUGH THE REAL MIGRATIONS, loads synthetic fixtures and runs:
#   1. the regression suite (as the real roles)      2. the concurrency races
#   3. drift checks: migrations vs src/db/schema.ts, migration integrity, catalog vs committed signature
# Exits non-zero on any failed assertion, SQL or migration error, or drift (CI fails with it).
# DESTRUCTIVE: drops and recreates its database and the dv_* roles. Refuses anything but a throwaway server.
set -euo pipefail
cd "$(dirname "$0")/../.."
ROOT=$(pwd)
DB=${DB:-dv_test}
source scripts/db/lib.sh
dv_guard
dv_fresh_db

echo "== deployment environment: test (as dv_owner)"
"${PSQL[@]}" -d "$DB" -c "SET ROLE dv_owner" -c "INSERT INTO content.deployment_environment(environment, note) VALUES ('test', 'disposable test database')" >/dev/null

echo "== synthetic fixtures (as dv_owner)"
( echo "SET ROLE dv_owner;"; cat db/fixtures/synthetic.sql ) | "${PSQL[@]}" -d "$DB" >/dev/null

echo "== drift checks"
# 1. the TypeScript schema must need no new migration
TMP=$(mktemp -d -p "$ROOT/.local" drift.XXXXXX); trap 'rm -rf "$TMP"' EXIT
cp -r drizzle "$TMP/drizzle"
cat > "$TMP/drizzle.config.ts" <<CFG
import { defineConfig } from "drizzle-kit";
export default defineConfig({ dialect: "postgresql", schema: "./src/db/schema.ts", out: "${TMP#$ROOT/}/drizzle", schemaFilter: ["content", "audit"], strict: true });
CFG
GEN=$(npx --no-install drizzle-kit generate --config "$TMP/drizzle.config.ts" 2>&1 || true)
if echo "$GEN" | grep -q "No schema changes"; then echo "schema.ts and migrations agree (no schema changes)"; else echo "$GEN" | tail -5; echo "DRIFT: src/db/schema.ts has changes without a migration"; exit 1; fi
# 2. migration files and journal are consistent
npx --no-install drizzle-kit check --config "$TMP/drizzle.config.ts" >/dev/null 2>&1 && echo "migration journal consistent" || { echo "DRIFT: drizzle-kit check failed"; exit 1; }
# 3. the migrated catalog must match the committed signature
"${PSQL[@]}" -At -d "$DB" -f db/schema-signature.sql > "$TMP/signature.txt"
if diff -u db/schema-signature.txt "$TMP/signature.txt" > "$TMP/sig.diff"; then echo "catalog matches db/schema-signature.txt"
elif [[ "${DISHVERSE_ACCEPT_SIGNATURE:-}" == "yes" ]]; then
  grep '^[-+][^-+]' "$TMP/sig.diff" || true
  cp "$TMP/signature.txt" db/schema-signature.txt; echo "signature UPDATED (review the lines above and commit them with the migration)"
else head -30 "$TMP/sig.diff"; echo "DRIFT: database structure differs from db/schema-signature.txt"; echo "(after reviewing a deliberate change: DISHVERSE_ACCEPT_SIGNATURE=yes)"; exit 1; fi

echo "== regression suite"
"${PSQL[@]}" -d "$DB" -f db/tests/regression.sql

echo "== concurrency suite"
bash db/tests/concurrency.sh "$DB"

echo "ALL DATABASE CHECKS PASSED"
