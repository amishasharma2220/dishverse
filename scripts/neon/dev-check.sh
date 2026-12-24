#!/usr/bin/env bash
# Dishverse Phase 2.7, step 2: compatibility checks on a DISPOSABLE Neon development branch.
#
# Reads two connection strings from .env.local (git-ignored) and never prints them:
#   NEON_DEV_DIRECT_URL   direct connection to the disposable branch (host without -pooler)
#   NEON_DEV_POOLED_URL   pooled connection to the same branch (host with -pooler)
#   NEON_DEV_BRANCH_IS_DISPOSABLE=yes
#
# It creates the dv_* roles and the content, pub, audit and ext schemas, loads the approved
# Phase 2.6B design with synthetic fixtures, runs the regression and concurrency suites, and tests
# the pooled connection. Results go to .local/neon-dev-check-results.txt (no secrets in it).
# Run it only against a throwaway branch: it refuses a database that already holds other data.
set -euo pipefail
cd "$(dirname "$0")/../.."
ROOT=$(pwd)
DB_DIR="$ROOT/docs/architecture/database"
MARKER='dishverse-disposable-dev-check'
mkdir -p .local
OUT="$ROOT/.local/neon-dev-check-results.txt"
: > "$OUT"
say() { printf '%s\n' "$*" | tee -a "$OUT"; }
refuse() { say "REFUSED: $*"; exit 64; }

# ---------- prerequisites ----------
if ! command -v psql >/dev/null 2>&1; then
  echo "psql (the PostgreSQL client) was not found."
  echo "Install one of these, then run this script again:"
  echo "  - Homebrew:     brew install libpq   (then follow its note to add psql to your PATH)"
  echo "  - Postgres.app: https://postgresapp.com (includes psql)"
  exit 69
fi
[ -f .env.local ] || refuse ".env.local not found in the repository root (see .env.example)"
# .env.example is committed: it must only ever hold placeholders
if grep -qE 'npg_|@ep-[a-z]+-[a-z]+-[a-z0-9]+' .env.example 2>/dev/null; then
  refuse ".env.example contains a real connection string. Put real values only in .env.local, restore the placeholders, and reset the Neon password"
fi
# Parse KEY=VALUE lines without executing the file: connection strings contain & and ?, which a shell would act on.
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in ''|\#*) continue ;; esac
  key=${line%%=*}; val=${line#*=}
  case "$val" in \"*\") val=${val#\"}; val=${val%\"} ;; \'*\') val=${val#\'}; val=${val%\'} ;; esac
  case "$key" in NEON_DEV_DIRECT_URL|NEON_DEV_POOLED_URL|NEON_DEV_BRANCH_IS_DISPOSABLE) export "$key=$val" ;; esac
done < .env.local
[ "${NEON_DEV_BRANCH_IS_DISPOSABLE:-}" = "yes" ] || refuse "set NEON_DEV_BRANCH_IS_DISPOSABLE=yes in .env.local to confirm the branch is throwaway"
[ -n "${NEON_DEV_DIRECT_URL:-}" ] && [ -n "${NEON_DEV_POOLED_URL:-}" ] || refuse "NEON_DEV_DIRECT_URL and NEON_DEV_POOLED_URL must both be set"
host_of() { printf '%s' "$1" | sed -E 's#^[a-z]+://([^@/]*@)?([^:/?]+).*#\2#'; }
DHOST=$(host_of "$NEON_DEV_DIRECT_URL"); PHOST=$(host_of "$NEON_DEV_POOLED_URL")
if [ "${DISHVERSE_CHECK_LOCAL_REHEARSAL:-}" != "yes" ]; then
  case "$DHOST" in *.neon.tech) ;; *) refuse "direct host is not a Neon host" ;; esac
  case "$DHOST" in *-pooler*) refuse "NEON_DEV_DIRECT_URL points at the pooler; use the direct connection string" ;; esac
  case "$PHOST" in *-pooler*.neon.tech) ;; *) refuse "NEON_DEV_POOLED_URL must point at the -pooler host" ;; esac
fi
mask() { printf '%s' "$1" | sed -E 's/^(ep-[a-z]+)-[a-z0-9-]+/\1-…/'; }
export PGAPPNAME=dishverse-dev-check PGCONNECT_TIMEOUT=15
D() { psql -X -q -v ON_ERROR_STOP=1 "$NEON_DEV_DIRECT_URL" "$@"; }
DA() { psql -X -q -At -v ON_ERROR_STOP=1 "$NEON_DEV_DIRECT_URL" "$@"; }
P() { psql -X -q -At -v ON_ERROR_STOP=1 "$NEON_DEV_POOLED_URL" "$@"; }

say "Dishverse Neon development check — $(date -u '+%Y-%m-%d %H:%M UTC')"
say "direct host: $(mask "$DHOST")   pooled host: $(mask "$PHOST")"

# ---------- 1. what server and database are we on ----------
say ""; say "== 1. Server and database"
DA -c "SELECT 'server_version: ' || current_setting('server_version')" | tee -a "$OUT"
DA -c "SELECT 'database: ' || current_database() || ', encoding ' || pg_encoding_to_char(encoding) || ', provider ' || datlocprovider::text || ', collate ' || datcollate || ', ctype ' || datctype || coalesce(', icu ' || daticulocale, '') FROM pg_database WHERE datname = current_database()" | tee -a "$OUT"
DA -c "SELECT 'connected as: ' || current_user || CASE WHEN rolsuper THEN ' (superuser)' ELSE '' END || CASE WHEN rolcreaterole THEN ', can create roles' ELSE '' END FROM pg_roles WHERE rolname = current_user" | tee -a "$OUT"
VER=$(DA -c "SELECT current_setting('server_version_num')::int / 10000")
[ "$VER" = "16" ] || say "WARNING: PostgreSQL $VER, not 16. Create the project with Postgres 16 (decision D-050)."

# ---------- 2. safety: only an empty branch, or one this script prepared ----------
COMMENT=$(DA -c "SELECT coalesce(shobj_description(oid, 'pg_database'), '') FROM pg_database WHERE datname = current_database()")
OTHER=$(DA -c "SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
               WHERE n.nspname NOT IN ('pg_catalog','information_schema','pg_toast') AND n.nspname NOT LIKE 'pg_temp%'
                 AND n.nspname NOT LIKE 'pg_toast_temp%' AND n.nspname NOT IN ('content','pub','audit','ext','t')")
[ "$OTHER" = "0" ] || refuse "the database holds $OTHER object(s) outside the Dishverse schemas; use an empty, throwaway branch"
if [ "$COMMENT" = "$MARKER" ]; then
  say ""; say "== Re-run: removing the previous check's objects"
  D -c "DROP SCHEMA IF EXISTS t, pub, content, audit, ext CASCADE" >/dev/null
  for r in dv_web_reader dv_editor dv_owner; do
    D -c "DO \$\$ BEGIN IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$r') THEN EXECUTE 'DROP OWNED BY $r CASCADE'; EXECUTE 'DROP ROLE $r'; END IF; END \$\$" >/dev/null
  done
else
  N=$(DA -c "SELECT count(*) FROM pg_namespace WHERE nspname IN ('content','pub','audit','ext','t')")
  [ "$N" = "0" ] || refuse "Dishverse schemas exist but this script did not create them"
  R=$(DA -c "SELECT count(*) FROM pg_roles WHERE rolname IN ('dv_owner','dv_editor','dv_web_reader')")
  [ "$R" = "0" ] || refuse "dv_* roles already exist but this script did not create them"
fi
D -c "DO \$\$ BEGIN EXECUTE format('COMMENT ON DATABASE %I IS %L', current_database(), '$MARKER'); END \$\$" >/dev/null

# ---------- 3. roles, extension schema and extensions ----------
say ""; say "== 2. Roles and the dedicated extension schema"
D -f "$DB_DIR/00_bootstrap.sql" >/dev/null
D -c "GRANT dv_owner, dv_editor, dv_web_reader TO current_user" >/dev/null   # PG16: creating a role does not make you a member
D -c "CREATE SCHEMA content AUTHORIZATION dv_owner; CREATE SCHEMA pub AUTHORIZATION dv_owner; CREATE SCHEMA audit AUTHORIZATION dv_owner;" >/dev/null
DA -c "SELECT 'extension ' || e.extname || ' ' || e.extversion || ' in schema ' || n.nspname FROM pg_extension e JOIN pg_namespace n ON n.oid = e.extnamespace WHERE e.extname IN ('pg_trgm','unaccent') ORDER BY 1" | tee -a "$OUT"
DA -c "SELECT 'roles: ' || string_agg(rolname || CASE WHEN rolcanlogin THEN ' (login)' ELSE ' (no login)' END, ', ' ORDER BY rolname) FROM pg_roles WHERE rolname LIKE 'dv\_%'" | tee -a "$OUT"
DA -c "SELECT 'dv roles inside neon_superuser: ' || count(*) FROM pg_auth_members m JOIN pg_roles g ON g.oid = m.roleid JOIN pg_roles u ON u.oid = m.member WHERE g.rolname = 'neon_superuser' AND u.rolname LIKE 'dv\_%'" | tee -a "$OUT"

# ---------- 4. Devanagari trigrams (the Phase 2.6 locale risk) ----------
say ""; say "== 3. Trigrams and search keys (local PostgreSQL 16 with C.UTF-8 gave 6 / 0.625 / 0.545)"
DA -c "SET search_path = ext, pg_catalog; SELECT 'show_trgm(धनिया) count: ' || cardinality(show_trgm('धनिया')) || '   similarity(धनिया, धनियाँ): ' || round(similarity('धनिया','धनियाँ')::numeric, 3) || '   similarity(biryani, biriyani): ' || round(similarity('biryani','biriyani')::numeric, 3)" | tee -a "$OUT"
DA -c "SELECT 'unaccent(Crème brûlée): ' || ext.unaccent('Crème brûlée')" | tee -a "$OUT"

# ---------- 5. load the approved design as dv_owner ----------
say ""; say "== 4. Loading the Phase 2.6B design and synthetic fixtures (direct connection)"
for f in 01_schema.sql 02_evidence_geo.sql 03_ingredients_recipes.sql 04_rules.sql 05_views.sql 06_privileges.sql 07_fixtures.sql; do
  ( printf 'SET ROLE dv_owner;\n'; cat "$DB_DIR/$f" ) | D >/dev/null || { say "FAILED loading $f"; exit 1; }
  say "loaded $f"
done

# ---------- 6. regression and concurrency suites ----------
say ""; say "== 5. Regression suite (154 checks, run as the real roles)"
if D -f "$DB_DIR/08_tests.sql" > .local/regression.txt 2>&1; then
  tail -n 3 .local/regression.txt | tee -a "$OUT"
else
  grep -E "FAIL|ERROR" .local/regression.txt | tee -a "$OUT"; say "REGRESSION SUITE FAILED"; exit 1
fi
say ""; say "== 6. Concurrency suite (5 races, direct connection)"
bash "$DB_DIR/09_concurrency.sh" "$NEON_DEV_DIRECT_URL" 2>&1 | tee -a "$OUT"

# ---------- 7. pooled connection (PgBouncer, transaction mode) ----------
say ""; say "== 7. Pooled connection"
P -c "SELECT 'pooled server_version: ' || current_setting('server_version')" | tee -a "$OUT"
P -c "BEGIN" -c "SET LOCAL ROLE dv_web_reader" \
  -c "SELECT 'web reader via pooler: ' || (SELECT count(*) FROM pub.recipe) || ' public recipes; search(हल्दी) -> ' || coalesce((SELECT slug FROM pub.search('हल्दी') LIMIT 1), 'none')" -c "COMMIT" | tee -a "$OUT"
if P -c "BEGIN" -c "SET LOCAL ROLE dv_web_reader" -c "SELECT count(*) FROM content.recipe" >/dev/null 2>.local/denied.txt; then
  say "FAIL: web reader read an editorial table through the pooler"; exit 1
else
  say "web reader denied editorial table via pooler: $(grep -o 'permission denied[^"]*' .local/denied.txt | head -1)"
fi
BEFORE=$(P -c "SELECT count(*) FROM pub.recipe WHERE slug = 'fixture-search-demo'")
P -c "BEGIN" -c "SET LOCAL ROLE dv_editor" -c "SELECT content.withdraw_recipe((SELECT id FROM content.recipe WHERE slug='fixture-search-demo'), 1, 'pooled withdrawal test')" -c "COMMIT" >/dev/null
MID=$(P -c "SELECT count(*) FROM pub.recipe WHERE slug = 'fixture-search-demo'")
P -c "BEGIN" -c "SET LOCAL ROLE dv_editor" -c "SELECT content.publish_recipe_version((SELECT version_id FROM content.recipe_version_claim rc JOIN content.recipe_version v ON v.id = rc.version_id JOIN content.recipe r ON r.id = v.recipe_id WHERE r.slug='fixture-search-demo' LIMIT 1), 1, 'pooled republish test')" -c "COMMIT" >/dev/null
AFTER=$(P -c "SELECT count(*) FROM pub.recipe WHERE slug = 'fixture-search-demo'")
if [ "$BEFORE/$MID/$AFTER" = "1/0/1" ]; then
  say "controlled withdraw and publish through the pooler (as dv_editor): visible 1 -> 0 -> 1 OK"
else
  say "FAIL: withdraw/publish through the pooler gave $BEFORE -> $MID -> $AFTER"; exit 1
fi
LEAK=$(P -c "SELECT current_user")
say "role after the pooled transactions: $LEAK (SET LOCAL does not leak into the pooled session)"

say ""; say "ALL NEON CHECKS PASSED"
say "This branch now holds synthetic test data only. Delete it in the Neon console when you no longer need it."
