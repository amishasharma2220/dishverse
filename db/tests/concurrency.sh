#!/usr/bin/env bash
# Dishverse Phase 2.6B concurrency tests: two real sessions race each other.
# Session A opens a transaction and holds it; session B starts once A signals, must wait, then
# see A's committed result. Runs after the regression suite on the same disposable database.
set -uo pipefail
DB=${1:-dv_test}
PSQL=(psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB")
fail=0; pass=0
TMP=$(mktemp -d)
# SQL-level guard: refuses a database without the disposable marker or in production
"${PSQL[@]}" -f "$(dirname "$0")/guard.sql" || { echo "REFUSED by db/tests/guard.sql"; exit 64; }

sql() { "${PSQL[@]}" -c "SET ROLE dv_editor" -c "$1"; }
HOLD=${CONCURRENCY_HOLD_SECONDS:-4}
# race NAME "A statement" "B statement"
# A runs its statement inside an open transaction, then signals through a file and holds the
# transaction for HOLD seconds. B starts only after the signal, so B always meets A's lock, however
# slow the network is (a fixed head start failed on a distant Neon region). B's statement is timed,
# so each check can also prove that B waited.
race() {
  local name=$1
  # self-test only: delay A's start to imitate a slow network (B must still wait for A)
  ( sleep "${CONCURRENCY_SIMULATE_SLOW_A:-0}"; "${PSQL[@]}" -c "SET ROLE dv_editor" -c "BEGIN" -c "$2" -c "\\! touch $TMP/$name.ready" \
                 -c "SELECT pg_sleep($HOLD)" -c "COMMIT" >"$TMP/$name.a" 2>&1; echo $? >"$TMP/$name.a.rc" ) &
  local i=0
  while [ ! -f "$TMP/$name.ready" ] && [ $i -lt 600 ]; do sleep 0.1; i=$((i+1)); done
  if [ -f "$TMP/$name.ready" ]; then
    ( "${PSQL[@]}" -c "\\timing on" -c "SET ROLE dv_editor" -c "$3" >"$TMP/$name.b" 2>&1; echo $? >"$TMP/$name.b.rc" ) &
  else
    echo "session A never reached its hold point" >"$TMP/$name.b"; echo 99 >"$TMP/$name.b.rc"
  fi
  wait
}
# milliseconds B's statement took (the last timing line psql printed)
waited_ms() { grep -o 'Time: [0-9.]*' "$TMP/$1.b" | tail -1 | sed 's/Time: //; s/\..*//'; }
waited() { local ms; ms=$(waited_ms "$1"); [ -n "$ms" ] && [ "$ms" -ge 500 ]; }
check() {  # check NAME DESCRIPTION CONDITION
  if eval "$3"; then echo "PASS  $1 $2 (B waited $(waited_ms "$1") ms)"; pass=$((pass+1));
  else echo "FAIL  $1 $2"; echo "  A: $(cat "$TMP/$1.a" 2>/dev/null | tr '\n' ' ')"; echo "  B: $(cat "$TMP/$1.b" 2>/dev/null | tr '\n' ' ')"; fail=$((fail+1)); fi
}
val() { "${PSQL[@]}" -c "$1"; }

# ---------- setup: synthetic drafts (editor) ----------
"${PSQL[@]}" >/dev/null <<'SQL'
SET ROLE dv_editor;
DO $$ DECLARE s text; r bigint; v bigint; g bigint; n int; BEGIN
  FOREACH s IN ARRAY ARRAY['conc-lock','conc-edit','conc-insert','conc-pub','conc-rev','conc-move','conc-evid'] LOOP
    INSERT INTO content.recipe(slug, dish_id, is_synthetic) SELECT s, id, true FROM content.dish WHERE slug='biryani' RETURNING id INTO r;
    FOR n IN 1 .. CASE WHEN s = 'conc-pub' THEN 2 ELSE 1 END LOOP
      INSERT INTO content.recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
      VALUES (r, n, s, 4, 10, 10, 20, 1, 1) RETURNING id INTO v;
      INSERT INTO content.ingredient_group(version_id,position,name) VALUES (v,1,'Main') RETURNING id INTO g;
      INSERT INTO content.recipe_ingredient(version_id,group_id,position,ingredient_id,quantity_min,unit_code)
      SELECT v, g, 1, id, 100, 'g' FROM content.ingredient WHERE slug='potato';
      INSERT INTO content.recipe_step(version_id,position,instruction) VALUES (v,1,'Synthetic step.');
      INSERT INTO content.recipe_version_claim SELECT v, id, 'characteristic' FROM content.claim WHERE claim_key='C9050';
    END LOOP;
  END LOOP;
END $$;
-- conc-pub (both versions) and conc-rev reach Editorial reviewed
SELECT content.lock_version(v.id,1), content.record_verification(v.id,'source_verified','passed',1,'evidence ok'),
       content.record_verification(v.id,'editorial_reviewed','passed',2,'review',t.ok_checklist())
  FROM content.recipe_version v JOIN content.recipe r ON r.id=v.recipe_id WHERE r.slug IN ('conc-pub','conc-rev','conc-evid') ORDER BY v.id;
SQL

V() { val "SELECT t.ver('$1',$2)"; }
VL=$(V conc-lock 1); VE=$(V conc-edit 1); VI=$(V conc-insert 1); VP1=$(V conc-pub 1); VP2=$(V conc-pub 2); VR=$(V conc-rev 1); VM=$(V conc-move 1); VV=$(V conc-evid 1)

# C1: two sessions lock the same version
race C1 "SELECT content.lock_version($VL,1)" "SELECT content.lock_version($VL,2)"
check C1 "double lock: first wins, second waits and is refused" \
  'waited C1 && [[ $(cat $TMP/C1.a.rc) == 0 && $(cat $TMP/C1.b.rc) != 0 ]] && grep -q "already locked" $TMP/C1.b && [[ $(val "SELECT locked_by FROM content.recipe_version WHERE id=$VL") == 1 ]]'

# C2: A deletes the only step while B tries to lock; B must validate what A committed
race C2 "DELETE FROM content.recipe_step WHERE version_id=$VE" "SELECT content.lock_version($VE,1)"
check C2 "edit vs lock: lock waits for the edit, then validation sees it and refuses" \
  'waited C2 && grep -q "validation problem" $TMP/C2.b && [[ $(val "SELECT locked_at IS NULL FROM content.recipe_version WHERE id=$VE") == t ]]'

# C3: A locks while B inserts a step into the same version
race C3 "SELECT content.lock_version($VI,1)" "INSERT INTO content.recipe_step(version_id,position,instruction) VALUES ($VI,2,'late edit')"
check C3 "lock vs insert: the insert waits, then is refused because the version is locked" \
  'waited C3 && grep -q "locked recipe version" $TMP/C3.b && [[ $(val "SELECT count(*) FROM content.recipe_step WHERE version_id=$VI") == 1 ]]'

# C4: two sessions publish different versions of one recipe
race C4 "SELECT content.publish_recipe_version($VP1,1,'release v1')" "SELECT content.publish_recipe_version($VP2,2,'release v2')"
AUD=$(val "SELECT string_agg(action || coalesce(':' || previous_version_id, ''), ',' ORDER BY id) FROM audit.publication_event WHERE entity='recipe' AND entity_id=t.rid('conc-pub')")
PTR=$(val "SELECT version_id FROM content.recipe_publication WHERE recipe_id=t.rid('conc-pub')")
check C4 "concurrent publication: serialised; audit shows publish then replace with the right previous version" \
  'waited C4 && [[ $(cat $TMP/C4.a.rc) == 0 && $(cat $TMP/C4.b.rc) == 0 && "$AUD" == "publish,replace:$VP1" && "$PTR" == "$VP2" ]]'

# C5: A revokes the editorial review while B publishes the same version
race C5 "SELECT content.record_verification($VR,'editorial_reviewed','revoked',1,'problem found')" "SELECT content.publish_recipe_version($VR,1,'release')"
NPUB=$(val "SELECT count(*) FROM content.recipe_publication WHERE recipe_id=t.rid('conc-rev')")
check C5 "revocation vs publication: publication waits, then sees the revocation and is refused" \
  'waited C5 && grep -q "Editorial reviewed" $TMP/C5.b && [[ "$NPUB" == 0 ]]'

# C6 (2.7): A locks a version while B moves its recipe to another dish
race C6 "SELECT content.lock_version($VM,1)" "UPDATE content.recipe SET dish_id=(SELECT id FROM content.dish WHERE slug='pulao') WHERE slug='conc-move'"
check C6 "lock vs re-association: the move waits, then is refused because a version is now locked" \
  'waited C6 && grep -q "fixed once a version is locked" $TMP/C6.b && [[ $(val "SELECT d.slug FROM content.recipe r JOIN content.dish d ON d.id=r.dish_id WHERE r.slug='"'"'conc-move'"'"'") == biryani ]]'

# C7 (2.7): A weakens a source the claim rests on while B publishes a recipe relying on that claim
race C7 "UPDATE content.source SET credibility='C' WHERE source_key='S9008'" "SELECT content.publish_recipe_version($VV,1,'release',true)"
NPUB=$(val "SELECT count(*) FROM content.recipe_publication WHERE recipe_id=t.rid('conc-evid')")
check C7 "evidence change vs publication: publication waits, then sees Source verified revoked and is refused" \
  'waited C7 && [[ $(cat $TMP/C7.a.rc) == 0 ]] && grep -q "Editorial reviewed" $TMP/C7.b && [[ "$NPUB" == 0 && $(val "SELECT content.version_status($VV)") == draft ]]'

rm -rf "$TMP"
echo "concurrency: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
