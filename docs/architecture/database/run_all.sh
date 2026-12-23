#!/usr/bin/env bash
# Rebuild a disposable PostgreSQL database, load the design and run every test.
# Exits non-zero on any SQL error, any failed assertion, or any concurrency failure (CI-ready).
set -euo pipefail
cd "$(dirname "$0")"

PGHOST=${PGHOST:-/tmp/pgscratch}; PGPORT=${PGPORT:-55432}; PGUSER=${PGUSER:-dv}; DB=${DB:-dv_test}
export PGHOST PGPORT PGUSER
PSQL=(psql -X -q -v ON_ERROR_STOP=1)
MARKER='dishverse-disposable-test-database'

# ---------- safety guard: this runner DROPS and recreates the database and the dv_* roles ----------
refuse() { echo "REFUSED: $*" >&2; exit 64; }
unset PGSERVICE PGSERVICEFILE                     # no hidden connection settings
[[ -n "${DATABASE_URL:-}" ]] && refuse "DATABASE_URL is set; unset it. This runner never uses application connection strings."
[[ "${DISHVERSE_DISPOSABLE_TEST_DB:-}" == "yes" ]] || refuse "set DISHVERSE_DISPOSABLE_TEST_DB=yes to confirm the target is a throwaway database"
case "$PGHOST" in
  /*|localhost|127.0.0.1|::1) ;;                  # a local socket or loopback only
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

"${PSQL[@]}" -d postgres -c "DROP DATABASE IF EXISTS $DB WITH (FORCE)" >/dev/null
for r in dv_web_reader dv_editor dv_owner; do
  "${PSQL[@]}" -d postgres -c "DO \$\$ BEGIN IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname='$r') THEN
     EXECUTE 'DROP OWNED BY $r CASCADE'; EXECUTE 'DROP ROLE $r'; END IF; END \$\$" >/dev/null 2>&1 || true
done
"${PSQL[@]}" -d postgres -c "CREATE DATABASE $DB TEMPLATE template0 ENCODING 'UTF8' LOCALE 'C.UTF-8'" -c "COMMENT ON DATABASE $DB IS '$MARKER'"

echo "== bootstrap (administrator)"
"${PSQL[@]}" -d "$DB" -f 00_bootstrap.sql
"${PSQL[@]}" -d "$DB" -c "CREATE SCHEMA content AUTHORIZATION dv_owner; CREATE SCHEMA pub AUTHORIZATION dv_owner; CREATE SCHEMA audit AUTHORIZATION dv_owner;"

echo "== schema, rules, views, privileges and fixtures (as dv_owner)"
for f in 01_schema.sql 02_evidence_geo.sql 03_ingredients_recipes.sql 04_rules.sql 05_views.sql 06_privileges.sql 07_fixtures.sql; do
  "${PSQL[@]}" -d "$DB" -c "SET ROLE dv_owner" -f <(echo "SET ROLE dv_owner;"; cat "$f") >/dev/null || { echo "FAILED loading $f"; exit 1; }
done

echo "== regression tests"
"${PSQL[@]}" -d "$DB" -f 08_tests.sql

echo "== concurrency tests"
bash 09_concurrency.sh "$DB"

echo "ALL CHECKS PASSED"
