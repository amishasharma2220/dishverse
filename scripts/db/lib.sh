# Shared by the destructive database runners (scripts/db/test.sh, scripts/db/cli-test.sh). Source it; do not run it.
# dv_guard refuses anything but a local throwaway server; dv_fresh_db drops and recreates $DB through the real
# bootstrap and migrations. Both exit the calling script on any problem.
ROOT=$(pwd)
PGHOST=${PGHOST:-/tmp/pgscratch}; PGPORT=${PGPORT:-55432}; PGUSER=${PGUSER:-dv}; DB=${DB:-dv_test}
export PGHOST PGPORT PGUSER
PSQL=(psql -X -q -v ON_ERROR_STOP=1)
MARKER='dishverse-disposable-test-database'

dv_guard() {
refuse() { echo "REFUSED: $*" >&2; exit 64; }
unset PGSERVICE PGSERVICEFILE
[[ -n "${DATABASE_URL:-}${DATABASE_URL_WEB:-}${DATABASE_URL_MIGRATOR:-}${DATABASE_URL_EDITOR:-}" ]] && refuse "an application DATABASE_URL* is set in the environment; unset it. This runner never uses application connection strings."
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

}

dv_fresh_db() {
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
}
