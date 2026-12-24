#!/usr/bin/env bash
# Builds a throwaway PostgreSQL 16 database THROUGH THE REAL MIGRATIONS, loads synthetic fixtures and runs:
#   1. the regression suite (as the real roles)      2. the concurrency races
#   3. drift checks: migrations vs src/db/schema.ts, migration integrity, catalog vs committed signature
# Exits non-zero on any failed assertion, SQL or migration error, or drift (CI fails with it).
# DESTRUCTIVE: drops and recreates its database and the dv_* roles. Refuses anything but a throwaway server.
set -euo pipefail
cd "$(dirname "$0")/../.."
ROOT=$(pwd)
PGHOST=${PGHOST:-/tmp/pgscratch}; PGPORT=${PGPORT:-55432}; PGUSER=${PGUSER:-dv}; DB=${DB:-dv_test}
export PGHOST PGPORT PGUSER
PSQL=(psql -X -q -v ON_ERROR_STOP=1)
MARKER='dishverse-disposable-test-database'

# ---------- safety guard ----------
refuse() { echo "REFUSED: $*" >&2; exit 64; }
unset PGSERVICE PGSERVICEFILE
[[ -n "${DATABASE_URL:-}${DATABASE_URL_WEB:-}${DATABASE_URL_MIGRATOR:-}" ]] && refuse "an application DATABASE_URL* is set in the environment; unset it. This runner never uses application connection strings."
[[ "${DISHVERSE_DISPOSABLE_TEST_DB:-}" == "yes" ]] || refuse "set DISHVERSE_DISPOSABLE_TEST_DB=yes to confirm the target is a throwaway database"
case "$PGHOST" in
  /*|localhost|127.0.0.1|::1) ;;
  *) refuse "host '$PGHOST' is not local; Neon, shared and production servers are never allowed" ;;
esac
[[ "$PGHOST" == *neon* ]] && refuse "Neon host"
[[ "$DB" =~ ^dv_[a-z0-9_]*test[a-z0-9_]*$ ]] || refuse "database name '$DB' must look like dv_*test* (for example dv_test)"
EXISTS=$("${PSQL[@]}" -At -d postgres -c "SELECT 1 FROM pg_database WHERE datname = '$DB'")
if [[ "$EXISTS" == 1 ]]; then
  COMMENT=$("${PSQL[@]}" -At -d postgres -c "SELECT shobj_description(oid, 'pg_database') FROM pg_database WHERE datname = '$DB'")
  [[ "$COMMENT" == "$MARKER" ]] || refuse "database '$DB' exists but was not created by this runner (no marker); it may hold data"
fi
OTHER=$("${PSQL[@]}" -At -d postgres -c "SELECT count(*) FROM pg_database WHERE datname NOT IN ('postgres','template0','template1')
          AND coalesce(shobj_description(oid,'pg_database'),'') <> '$MARKER' AND datname <> '$DB'")
[[ "$OTHER" == 0 ]] || refuse "the server holds $OTHER other database(s); run only on a server used for nothing but these tests"

# ---------- fresh database and roles ----------
"${PSQL[@]}" -d postgres -c "DROP DATABASE IF EXISTS $DB WITH (FORCE)" >/dev/null
for r in dv_web dv_editor_cli dv_migrator dv_web_reader dv_editor dv_owner; do
  "${PSQL[@]}" -d postgres -c "DO \$\$ BEGIN IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname='$r') THEN
     EXECUTE 'DROP OWNED BY $r CASCADE'; EXECUTE 'DROP ROLE $r'; END IF; END \$\$" >/dev/null 2>&1 || true
done
mkdir -p .local
"${PSQL[@]}" -d postgres -c "CREATE DATABASE $DB TEMPLATE template0 ENCODING 'UTF8' LOCALE 'C.UTF-8'" -c "COMMENT ON DATABASE $DB IS '$MARKER'"
echo "== bootstrap (administrator)"
"${PSQL[@]}" -d "$DB" -f db/bootstrap.sql >/dev/null
MIG_PW=$(openssl rand -hex 16)
"${PSQL[@]}" -d "$DB" -c "ALTER ROLE dv_migrator PASSWORD '$MIG_PW'" >/dev/null

# connection string for the migration role; the password travels only in PGPASSWORD, never in the URL
if [[ "$PGHOST" == /* ]]; then
  MIG_URL="postgresql://dv_migrator@localhost/${DB}?host=${PGHOST}&port=${PGPORT}"
else
  MIG_URL="postgresql://dv_migrator@${PGHOST}:${PGPORT}/${DB}"
fi

echo "== migrations (drizzle-kit migrate, as dv_migrator acting as dv_owner)"
PGPASSWORD="$MIG_PW" DATABASE_URL_MIGRATOR="$MIG_URL" npx --no-install drizzle-kit migrate > .local/migrate.log 2>&1 \
  || { cat .local/migrate.log; rm -f .local/migrate.log; echo "MIGRATION FAILED"; exit 1; }
rm -f .local/migrate.log
"${PSQL[@]}" -At -d "$DB" -c "SELECT 'applied migrations: ' || count(*) FROM drizzle.__drizzle_migrations"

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
