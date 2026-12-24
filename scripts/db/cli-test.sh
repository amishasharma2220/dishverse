#!/usr/bin/env bash
# End-to-end test of the editorial command line on a throwaway database built through the real migrations:
# role restrictions, dataset validation, dry-run and real imports, re-import, the state the biryani research
# must stay in (all Draft, nothing assessed, read or published), the refusals that keep real recipes
# unpublished, the synthetic demo published through the CLI, and the production refusals.
# DESTRUCTIVE and guarded exactly like scripts/db/test.sh.
set -euo pipefail
cd "$(dirname "$0")/../.."
DB=${DB:-dv_cli_test}
source scripts/db/lib.sh
dv_guard
dv_fresh_db
"${PSQL[@]}" -d "$DB" -c "SET ROLE dv_owner" -c "INSERT INTO content.deployment_environment(environment, note) VALUES ('test', 'CLI test database')" >/dev/null

PASS=0; FAIL=0
ok()   { PASS=$((PASS+1)); printf 'PASS  %s\n' "$1"; }
bad()  { FAIL=$((FAIL+1)); printf 'FAIL  %s\n' "$1"; [[ -n "${2:-}" ]] && printf '      %s\n' "$2" | head -c 2000; echo; }
q()    { "${PSQL[@]}" -At -d "$DB" -c "$1"; }

# connection strings for the CLI; passwords travel only in PGPASSWORD
url() { if [[ "$PGHOST" == /* ]]; then echo "postgresql://$1@localhost/${DB}?host=${PGHOST}&port=${PGPORT}"; else echo "postgresql://$1@${PGHOST}:${PGPORT}/${DB}"; fi; }
EDITOR_PW=$(openssl rand -hex 16); WEB_PW=$(openssl rand -hex 16)
q "ALTER ROLE dv_editor_cli PASSWORD '$EDITOR_PW'" >/dev/null
q "ALTER ROLE dv_web PASSWORD '$WEB_PW'" >/dev/null
export DISHVERSE_EDITOR="Test editor"
cli()      { PGPASSWORD="$EDITOR_PW" DATABASE_URL_EDITOR="$(url dv_editor_cli)" node --disable-warning=ExperimentalWarning src/cli/main.mts "$@" 2>&1; }
cli_as()   { local u=$1 pw=$2; shift 2; PGPASSWORD="$pw" DATABASE_URL_EDITOR="$(url "$u")" node --disable-warning=ExperimentalWarning src/cli/main.mts "$@" 2>&1; }
expect_ok()   { local name=$1; shift; local out; if out=$("$@"); then ok "$name"; else bad "$name" "$out"; fi; }
expect_fail() { local name=$1 frag=$2; shift 2; local out; if out=$("$@"); then bad "$name (it succeeded)" "$out"; elif grep -qF -- "$frag" <<<"$out"; then ok "$name"; else bad "$name (wrong reason)" "$out"; fi; }

echo "== role restrictions"
expect_fail "K01 refuses the web reader login" "refusing to work as" cli_as dv_web "$WEB_PW" status
expect_fail "K02 refuses a superuser" "refusing to work as" cli_as "$PGUSER" "${PGPASSWORD:-}" status
MIG_PW=$(openssl rand -hex 16); q "ALTER ROLE dv_migrator PASSWORD '$MIG_PW'" >/dev/null
expect_fail "K03 refuses the migration login (owner)" "refusing to work as" cli_as dv_migrator "$MIG_PW" status
expect_fail "K04 refuses a missing connection string" "DATABASE_URL_EDITOR is not set" env -u DATABASE_URL_EDITOR node --disable-warning=ExperimentalWarning src/cli/main.mts status
OUT=$(cli_as dv_editor_cli wrong-password status || true)
if grep -q "$(url dv_editor_cli)" <<<"$OUT" || grep -q "$EDITOR_PW" <<<"$OUT"; then bad "K05 a failed connection never prints the connection string"; else ok "K05 a failed connection never prints the connection string"; fi
expect_ok "K06 connects as the editor login" cli status

echo "== editors and validation"
expect_fail "K07 writes need a named editor" "no editor called" cli import data/reference
expect_ok "K08 add an editor" cli editor add "Test editor"
expect_ok "K09 validate the research dataset offline" node --disable-warning=ExperimentalWarning src/cli/main.mts validate data/research/biryani
TMPD=$(mktemp -d -p .local bad-dataset.XXXXXX); trap 'rm -rf "$TMPD"' EXIT
cp -r data/research/biryani/. "$TMPD"/
python3 - "$TMPD/sources.json" <<'PY'
import json,sys; d=json.load(open(sys.argv[1])); d['sources'][0]['key']='X1'; json.dump(d,open(sys.argv[1],'w'))
PY
expect_fail "K10 validation names the bad field" "sources.0.key" node --disable-warning=ExperimentalWarning src/cli/main.mts validate "$TMPD"
cp data/research/biryani/sources.json "$TMPD"/
python3 - "$TMPD/dataset.json" <<'PY'
import json,sys; d=json.load(open(sys.argv[1])); d['synthetic']=True; json.dump(d,open(sys.argv[1],'w'))
PY
expect_fail "K11 a synthetic dataset cannot carry shared records (dishes, places, ingredients)" "may hold only" node --disable-warning=ExperimentalWarning src/cli/main.mts validate "$TMPD"

echo "== imports"
expect_ok "K12 import the shared vocabulary" cli import data/reference
OUT=$(cli import data/research/biryani --dry-run) && grep -q "DRY RUN" <<<"$OUT" && [[ $(q "SELECT count(*) FROM content.source") == 0 ]] \
  && ok "K13 a dry run checks everything and saves nothing" || bad "K13 a dry run checks everything and saves nothing" "$OUT"
expect_ok "K14 import the biryani research" cli import data/research/biryani
OUT=$(cli import data/research/biryani)
if grep -q "Saved: 0 created" <<<"$OUT" && ! grep -q "differ from the file" <<<"$OUT"; then ok "K15 importing again creates nothing and finds no differences"; else bad "K15 importing again creates nothing and finds no differences" "$OUT"; fi

echo "== the research stays where it is"
[[ $(q "SELECT count(*) FROM content.source") == 61 && $(q "SELECT count(*) FROM content.claim") == 50 && $(q "SELECT count(*) FROM content.recipe") == 6 ]] \
  && ok "K16 61 sources, 50 claims and 6 recipes imported" || bad "K16 61 sources, 50 claims and 6 recipes imported" "$(q "SELECT (SELECT count(*) FROM content.source), (SELECT count(*) FROM content.claim), (SELECT count(*) FROM content.recipe)")"
[[ $(q "SELECT count(*) FROM content.version_state WHERE status <> 'draft' OR locked_at IS NOT NULL") == 0 ]] && ok "K17 all six recipes are unlocked Drafts" || bad "K17 all six recipes are unlocked Drafts"
[[ $(q "SELECT count(*) FROM content.claim WHERE evidence_status <> 'unassessed' OR public_state <> 'not_public'") == 0 ]] && ok "K18 no claim is assessed or approved by the import" || bad "K18 no claim is assessed or approved by the import"
[[ $(q "SELECT count(*) FROM content.source WHERE read_status = 'read_in_full'") == 0 ]] && ok "K19 no source is marked read in full" || bad "K19 no source is marked read in full"
[[ $(q "SELECT count(*) FROM content.recipe WHERE is_synthetic") == 0 && $(q "SELECT count(*) FROM content.claim WHERE is_synthetic") == 0 ]] && ok "K20 research records are not labelled synthetic" || bad "K20 research records are not labelled synthetic"
[[ $(q "SELECT identity_status || '/' || publication_state FROM content.variant WHERE slug = 'memoni'") == "provisional/draft" ]] && ok "K21 Memoni stays provisional and unpublished" || bad "K21 Memoni stays provisional and unpublished"
[[ $(q "SELECT count(*) FROM content.dish WHERE publication_state <> 'draft'") == 0 && $(q "SELECT count(*) FROM content.variant WHERE publication_state <> 'draft'") == 0 ]] && ok "K22 nothing is published" || bad "K22 nothing is published"
[[ $(q "SELECT count(*) FROM pub.recipe") == 0 && $(q "SELECT count(*) FROM pub.claim") == 0 ]] && ok "K23 the public views are empty" || bad "K23 the public views are empty"
[[ $(q "SELECT round(sum(ri.quantity_min)) FROM content.recipe_ingredient ri JOIN content.recipe_version v ON v.id = ri.version_id JOIN content.recipe r ON r.id = v.recipe_id JOIN content.ingredient i ON i.id = ri.ingredient_id WHERE r.slug = 'hyderabadi-kacchi-gosht-biryani' AND i.slug = 'basmati-rice'") == 600 ]] \
  && ok "K24 quantities arrive exactly (600 g basmati in the Hyderabadi draft)" || bad "K24 quantities arrive exactly"
[[ $(q "SELECT total_min FROM content.recipe_version v JOIN content.recipe r ON r.id = v.recipe_id WHERE r.slug = 'ambur-mutton-biryani'") == 185 ]] && ok "K25 times arrive exactly (Ambur 3 h 05 min)" || bad "K25 times arrive exactly"
[[ $(q "SELECT count(*) FROM content.recipe_step WHERE timer_seconds IS NOT NULL") -ge 25 ]] && ok "K26 step timers imported" || bad "K26 step timers imported"
[[ $(q "SELECT count(*) FROM content.claim_problem p JOIN content.claim c ON c.id = p.claim_id WHERE p.code = 'unassessed'") == 50 ]] && ok "K27 every real claim reports itself unassessed" || bad "K27 every real claim reports itself unassessed"

echo "== real recipes cannot move on without real evidence and review"
expect_ok "K28 a research draft can be checked" cli draft check thalassery-chicken-biryani
expect_fail "K29 publishing an unlocked draft is refused" "unlocked draft" cli publish thalassery-chicken-biryani --reason test --yes
expect_fail "K30 publishing needs --yes" "--yes" cli publish thalassery-chicken-biryani --reason test
expect_ok "K31 a draft can be locked (in this test database only)" cli lock thalassery-chicken-biryani
expect_fail "K32 Source verified is refused while claims are unassessed" "Source verified refused" cli verify thalassery-chicken-biryani --step source_verified --outcome passed --note "test"
expect_fail "K33 approving an unassessed claim is refused" "unassessed" cli claim approve C20
expect_ok "K34 a claim can be assessed" cli claim assess C20 --status verified --confidence high --rationale "Test assessment of the import pipeline only"
expect_fail "K35 but sources read only in extract still block it" "source_not_read_in_full" cli claim approve C20
expect_fail "K36 a recipe cannot be published past the database rules" "Editorial reviewed" cli publish thalassery-chicken-biryani --reason test --yes
expect_fail "K37 an unknown command is refused" "unknown command" cli frobnicate
expect_ok "K38 text that looks like SQL is stored as text" cli claim assess C21 --status verified --confidence high --rationale "x'; UPDATE content.deployment_environment SET environment='development'; --"
[[ $(q "SELECT environment FROM content.deployment_environment") == test ]] && ok "K39 parameters are never run as SQL" || bad "K39 parameters are never run as SQL"

echo "== synthetic demo through the CLI"
if OUT=$(PGPASSWORD="$EDITOR_PW" DATABASE_URL_EDITOR="$(url dv_editor_cli)" bash scripts/demo/publish-synthetic-demo.sh 2>&1); then ok "K40 the synthetic demo publishes through the editorial CLI"; else bad "K40 the synthetic demo publishes through the editorial CLI" "$(tail -15 <<<"$OUT")"; fi
[[ $(q "SELECT count(*) FROM pub.recipe WHERE is_synthetic") == 3 && $(q "SELECT count(*) FROM pub.recipe WHERE NOT is_synthetic") == 0 ]] && ok "K41 three synthetic recipes are live, labelled, and no real one" || bad "K41 three synthetic recipes are live, labelled, and no real one"
[[ $(q "SELECT count(*) FROM pub.claim WHERE NOT is_synthetic") == 0 && $(q "SELECT count(*) FROM pub.claim WHERE is_synthetic") -ge 9 ]] && ok "K42 only synthetic claims are public" || bad "K42 only synthetic claims are public"
[[ $(q "SELECT count(*) FROM pub.variant WHERE slug = 'memoni'") == 0 ]] && ok "K43 Memoni stays hidden" || bad "K43 Memoni stays hidden"
[[ $(q "SELECT count(*) FROM content.version_state s JOIN content.recipe r ON r.id = s.recipe_id WHERE NOT r.is_synthetic AND s.status <> 'draft'") == 0 ]] && ok "K44 every real recipe is still Draft" || bad "K44 every real recipe is still Draft"
OUT=$(cli import data/synthetic-demo); grep -q "Saved: 0 created" <<<"$OUT" && ok "K45 re-importing the demo changes nothing" || bad "K45 re-importing the demo changes nothing" "$OUT"

echo "== production"
q "UPDATE content.deployment_environment SET environment = 'production'" >/dev/null
[[ $(q "SELECT count(*) FROM pub.recipe") == 0 && $(q "SELECT count(*) FROM pub.claim") == 0 ]] && ok "K46 in production every synthetic record leaves the public views" || bad "K46 in production every synthetic record leaves the public views"
expect_fail "K47 in production a synthetic dataset is refused" "production database" cli import data/synthetic-demo
expect_fail "K48 in production the demo script refuses to run" "development or test" env PGPASSWORD="$EDITOR_PW" DATABASE_URL_EDITOR="$(url dv_editor_cli)" bash scripts/demo/publish-synthetic-demo.sh

echo
echo "cli: $PASS passed, $FAIL failed"
[[ $FAIL == 0 ]] || exit 1
