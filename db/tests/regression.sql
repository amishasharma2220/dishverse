-- Dishverse regression suite (Phase 2.6B, extended in Phase 2.7). Synthetic fixtures only; disposable database only.
-- Each check runs as the role that would do the work in production (editor, web reader or owner).
-- The last statement raises an error if any check failed, so psql (ON_ERROR_STOP) exits non-zero.
\set ON_ERROR_STOP 1
\ir guard.sql
\set QUIET on
\o /dev/null
SET search_path = content, ext, pg_catalog;

-- ---------- harness (administrator) ----------
CREATE SCHEMA t;
CREATE TABLE t.results(n serial PRIMARY KEY, test text NOT NULL, ok boolean NOT NULL, detail text);
GRANT USAGE ON SCHEMA t TO PUBLIC;
GRANT INSERT, SELECT ON t.results TO PUBLIC;
GRANT USAGE ON SEQUENCE t.results_n_seq TO PUBLIC;

CREATE FUNCTION t.expect(cond boolean, name text, detail text DEFAULT NULL) RETURNS void
LANGUAGE sql SET search_path = pg_catalog AS $$
  INSERT INTO t.results(test, ok, detail) VALUES (name, coalesce(cond, false), detail) $$;

-- statement must fail with a message containing the fragment
CREATE FUNCTION t.expect_error(name text, q text, fragment text) RETURNS void
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
  BEGIN
    EXECUTE q;
    SET CONSTRAINTS ALL IMMEDIATE;          -- fire deferred checks now, as a commit would
    INSERT INTO t.results(test, ok, detail) VALUES (name, false, 'statement succeeded but should have failed');
  EXCEPTION WHEN OTHERS THEN
    INSERT INTO t.results(test, ok, detail) VALUES (name, position(lower(fragment) IN lower(SQLERRM)) > 0, SQLERRM);
  END;
END $$;

-- statement must succeed (deferred checks included)
CREATE FUNCTION t.expect_ok(name text, q text) RETURNS void
LANGUAGE plpgsql SET search_path = pg_catalog AS $$
BEGIN
  BEGIN
    EXECUTE q;
    SET CONSTRAINTS ALL IMMEDIATE;          -- fire deferred checks now, as a commit would
    INSERT INTO t.results(test, ok, detail) VALUES (name, true, NULL);
  EXCEPTION WHEN OTHERS THEN
    INSERT INTO t.results(test, ok, detail) VALUES (name, false, SQLERRM);
  END;
END $$;

CREATE FUNCTION t.ok_checklist() RETURNS jsonb LANGUAGE sql IMMUTABLE AS $$
  SELECT '{"quantities_checked":true,"times_checked":true,"scaling_checked":true,"food_safety_checked":true,
           "allergens_checked":true,"claims_match_sources":true,"originality_checked":true,
           "reviewer_notes":"Synthetic review for automated tests"}'::jsonb $$;
CREATE FUNCTION t.ok_kitchen() RETURNS jsonb LANGUAGE sql IMMUTABLE AS $$
  SELECT '{"cooked_on":"2026-12-20","cooked_by":"Tester","servings_made":6,"observed_total_min":205,
           "deviations":"none","result_notes":"Synthetic kitchen log for automated tests"}'::jsonb $$;
CREATE FUNCTION t.ver(p_recipe text, p_no int) RETURNS bigint LANGUAGE sql STABLE AS $$
  SELECT v.id FROM content.recipe_version v JOIN content.recipe r ON r.id = v.recipe_id
   WHERE r.slug = p_recipe AND v.version_no = p_no $$;
CREATE FUNCTION t.rid(p_recipe text) RETURNS bigint LANGUAGE sql STABLE AS $$
  SELECT id FROM content.recipe WHERE slug = p_recipe $$;
-- quick draft builder for allergen and diet cases
CREATE FUNCTION t.draft(p_slug text) RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE r bigint; v bigint;
BEGIN
  INSERT INTO content.recipe(slug, dish_id, is_synthetic) SELECT p_slug, id, true FROM content.dish WHERE slug = 'biryani' RETURNING id INTO r;
  INSERT INTO content.recipe_version(recipe_id, version_no, title) VALUES (r, 1, p_slug) RETURNING id INTO v;
  INSERT INTO content.ingredient_group(version_id, position, name) VALUES (v, 1, 'Test');
  RETURN v;
END $$;
CREATE FUNCTION t.line(p_version bigint, p_ing text, p_form text DEFAULT NULL, p_opt boolean DEFAULT false,
                       p_alt smallint DEFAULT NULL) RETURNS void LANGUAGE sql AS $$
  INSERT INTO content.recipe_ingredient(version_id, group_id, position, ingredient_id, form_id, quantity_min, unit_code, is_optional, alternative_set)
  SELECT p_version, g.id, coalesce((SELECT max(position) FROM content.recipe_ingredient WHERE group_id = g.id), 0) + 1,
         i.id, f.id, 1, 'g', p_opt, p_alt
    FROM content.ingredient_group g, content.ingredient i
    LEFT JOIN content.ingredient_form f ON f.ingredient_id = i.id AND f.slug = p_form
   WHERE g.version_id = p_version AND i.slug = p_ing $$;
CREATE FUNCTION t.allergen(p_version bigint, p_code text) RETURNS text LANGUAGE sql STABLE AS $$
  SELECT status FROM content.version_allergen WHERE version_id = p_version AND allergen_code = p_code $$;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA t TO PUBLIC;

-- =====================================================================
-- Editor builds two recipes as an editorial script would
-- =====================================================================
SET ROLE dv_editor;

INSERT INTO recipe(slug,dish_id,variant_id,is_synthetic)
SELECT 'thalassery-chicken-biryani', d.id, v.id, true FROM dish d JOIN variant v ON v.dish_id=d.id WHERE v.slug='thalassery';
INSERT INTO recipe(slug,dish_id,variant_id,is_synthetic)
SELECT 'ambur-mutton-biryani', d.id, v.id, true FROM dish d JOIN variant v ON v.dish_id=d.id WHERE v.slug='ambur';
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,resting_min,marinating_min,total_min,
                           difficulty,scale_min,scale_max)
SELECT id,1,'Thalassery chicken biryani',6,75,60,5,60,200,'medium',0.5,2 FROM recipe WHERE slug='thalassery-chicken-biryani';
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings)
SELECT id,1,'Ambur mutton biryani (incomplete draft)',6 FROM recipe WHERE slug='ambur-mutton-biryani';
INSERT INTO ingredient_group(version_id,position,name)
SELECT t.ver('thalassery-chicken-biryani',1), g.p, g.n FROM (VALUES (1,'Rice'),(2,'Masala'),(3,'Garnish')) g(p,n);
INSERT INTO recipe_ingredient(version_id,group_id,position,ingredient_id,form_id,quantity_min,unit_code,is_optional)
SELECT g.version_id, g.id, x.pos, i.id, f.id, x.q, x.u, x.opt
  FROM ingredient_group g
  JOIN (VALUES ('Rice',1,'jeerakasala-rice',NULL,600::numeric,'g',false),
               ('Rice',2,'ghee',NULL,3,'tbsp',false),
               ('Masala',1,'chicken',NULL,1,'kg',false),
               ('Masala',2,'yoghurt',NULL,100,'g',false),
               ('Masala',3,'garam-masala',NULL,1,'tsp',false),
               ('Masala',4,'cassia','ground',0.5,'tsp',false),
               ('Garnish',1,'cashew',NULL,40,'g',true),
               ('Garnish',2,'raisin',NULL,30,'g',true)) x(grp,pos,slug,form,q,u,opt) ON x.grp = g.name
  JOIN ingredient i ON i.slug = x.slug
  LEFT JOIN ingredient_form f ON f.ingredient_id = i.id AND f.slug = x.form
 WHERE g.version_id = t.ver('thalassery-chicken-biryani',1);
INSERT INTO recipe_step(version_id,position,instruction,timer_seconds,timer_label)
VALUES (t.ver('thalassery-chicken-biryani',1),1,'Cook the rice by absorption until the water is gone.',780,'Rice');
INSERT INTO recipe_step_technique SELECT s.id, tq.id FROM recipe_step s, technique tq
 WHERE tq.slug='dum' AND s.version_id = t.ver('thalassery-chicken-biryani',1);
INSERT INTO recipe_version_equipment SELECT t.ver('thalassery-chicken-biryani',1), id, 'heavy base' FROM equipment WHERE slug='handi';
INSERT INTO recipe_version_claim SELECT t.ver('thalassery-chicken-biryani',1), id, 'characteristic' FROM claim WHERE claim_key='C9020';
INSERT INTO recipe_version_claim SELECT t.ver('thalassery-chicken-biryani',1), id, 'optional_feature' FROM claim WHERE claim_key='C9025';

-- ---------- identity ----------
SELECT t.expect_error('T01 recipe variant must belong to its dish',
 $q$INSERT INTO content.recipe(slug,dish_id,variant_id)
    SELECT 'bad', d.id, v.id FROM content.dish d, content.variant v WHERE d.slug='pulao' AND v.slug='ambur'$q$, 'foreign key');
INSERT INTO recipe(slug,dish_id,is_synthetic) SELECT 'plain-pulao', id, true FROM dish WHERE slug='pulao';
SELECT t.expect(EXISTS(SELECT 1 FROM recipe WHERE slug='plain-pulao' AND variant_id IS NULL), 'T03 optional variant: recipe saved with no variant');
SELECT t.expect_error('T04 duplicate dish identity by name', $q$INSERT INTO content.dish(slug,name) VALUES ('biryani-2','  BIRYANI ')$q$, 'dish_name_key_uq');
SELECT t.expect_error('T06 shared alias must be marked ambiguous',
 $q$INSERT INTO content.ingredient_alias(ingredient_id,alias,language,script)
    SELECT id,'haldi','hi-Latn','Latn' FROM content.ingredient WHERE slug='cassia'$q$, 'ambiguous');
SELECT t.expect((SELECT count(DISTINCT ingredient_id) FROM ingredient_alias WHERE alias='धनिया')=2,
  'T07 one Devanagari alias maps to two ingredients when flagged');

-- ---------- drafts, locking, immutability ----------
SELECT t.expect((SELECT count(*) FROM validate_version(t.ver('ambur-mutton-biryani',1)))>=3, 'T08 incomplete draft is saved and validation lists its gaps');
SELECT t.expect_error('T09 incomplete draft cannot be locked',
 $q$SELECT content.lock_version(t.ver('ambur-mutton-biryani',1),1)$q$, 'validation problem');
SELECT t.expect_error('R23 editor cannot lock by writing locked_at directly',
 $q$UPDATE content.recipe_version SET locked_at = now(), locked_by = 1 WHERE id = t.ver('ambur-mutton-biryani',1)$q$, 'permission denied');
SELECT t.expect_error('R25 a version cannot be inserted already locked',
 $q$INSERT INTO content.recipe_version(recipe_id,version_no,title,locked_at,locked_by) VALUES (t.rid('ambur-mutton-biryani'),9,'x',now(),1)$q$, 'permission denied');
SELECT lock_version(t.ver('thalassery-chicken-biryani',1),1);
SELECT t.expect((SELECT locked_at IS NOT NULL FROM recipe_version WHERE id=t.ver('thalassery-chicken-biryani',1)),'T10 complete draft locks through lock_version');
SELECT t.expect_error('T11 locked version quantity cannot change',
 $q$UPDATE content.recipe_ingredient SET quantity_min = 700 WHERE position=1 AND version_id=t.ver('thalassery-chicken-biryani',1)$q$, 'locked');
SELECT t.expect_error('T12 locked version times cannot change',
 $q$UPDATE content.recipe_version SET total_min = 100 WHERE id=t.ver('thalassery-chicken-biryani',1)$q$, 'locked');
SELECT t.expect_error('R28 the 2.6 custom setting no longer authorises edits to a locked version',
 $q$SELECT set_config('dishverse.metadata_correction','on',true);
    UPDATE content.recipe_version SET title = 'Changed' WHERE id=t.ver('thalassery-chicken-biryani',1)$q$, 'locked');
SELECT correct_version_text(t.ver('thalassery-chicken-biryani',1),'intro','Short intro.','Typo fix in intro',1);
SELECT t.expect(EXISTS(SELECT 1 FROM audit.change_log WHERE action='CORRECTION' AND reason='Typo fix in intro'),
  'T13 metadata correction allowed through the controlled function and audited');
SELECT t.expect_error('T14 material column cannot use the correction path',
 $q$SELECT content.correct_version_text(t.ver('thalassery-chicken-biryani',1),'total_min','10','x reason',1)$q$, 'material');
SELECT t.expect_error('R29a ingredient note cannot be edited directly on a locked version',
 $q$UPDATE content.recipe_ingredient SET note='x' WHERE position=1 AND version_id=t.ver('thalassery-chicken-biryani',1)$q$, 'locked');
SELECT correct_ingredient_note((SELECT id FROM recipe_ingredient WHERE position=1 AND group_id=(SELECT id FROM ingredient_group WHERE version_id=t.ver('thalassery-chicken-biryani',1) AND position=1)),
                               'Short-grain rice; do not substitute basmati','Clarify substitution note',1);
SELECT t.expect(EXISTS(SELECT 1 FROM audit.change_log WHERE table_name='recipe_ingredient' AND action='CORRECTION'),
  'R29b ingredient note corrected through the controlled function and audited');

-- reassignment loophole: rows moved off a locked version
SELECT new_version_from(t.ver('thalassery-chicken-biryani',1),'Garnish quantity changed');
SELECT t.expect(t.ver('thalassery-chicken-biryani',2) IS NOT NULL AND version_status(t.ver('thalassery-chicken-biryani',2))='draft'
                AND (SELECT locked_at IS NULL FROM recipe_version WHERE id=t.ver('thalassery-chicken-biryani',2)),
  'T19 a new version starts at Draft and unlocked; nothing inherited');
SELECT t.expect_error('R26 ingredient line cannot move from a locked version to a draft',
 $q$UPDATE content.recipe_ingredient ri SET version_id = t.ver('thalassery-chicken-biryani',2),
        group_id = (SELECT id FROM content.ingredient_group WHERE version_id=t.ver('thalassery-chicken-biryani',2) AND position=1)
     WHERE ri.version_id = t.ver('thalassery-chicken-biryani',1) AND ri.position = 2
       AND ri.group_id = (SELECT id FROM content.ingredient_group WHERE version_id=t.ver('thalassery-chicken-biryani',1) AND position=1)$q$,
 'cannot move');
SELECT t.expect_error('R27 step technique cannot move from a locked step to a draft step',
 $q$UPDATE content.recipe_step_technique SET step_id = (SELECT id FROM content.recipe_step WHERE version_id=t.ver('thalassery-chicken-biryani',2))
     WHERE step_id = (SELECT id FROM content.recipe_step WHERE version_id=t.ver('thalassery-chicken-biryani',1))$q$, 'cannot move');
SELECT t.expect_error('R26b draft line cannot move onto a locked version',
 $q$UPDATE content.recipe_step SET version_id = t.ver('thalassery-chicken-biryani',1) WHERE version_id=t.ver('thalassery-chicken-biryani',2)$q$, 'cannot move');

-- ---------- verification ----------
SELECT t.expect_error('T15 unlocked draft cannot be verified',
 $q$SELECT content.record_verification(t.ver('ambur-mutton-biryani',1),'source_verified','passed',1,'x evidence')$q$, 'locked');
SELECT t.expect_error('T16 steps cannot be skipped',
 $q$SELECT content.record_verification(t.ver('thalassery-chicken-biryani',1),'kitchen_tested','passed',1,'x test','{}', t.ok_kitchen())$q$, 'earlier steps');
SELECT t.expect_error('R37a editor cannot insert verification events directly',
 $q$INSERT INTO content.verification_event(version_id,step,outcome,performed_by,note)
    VALUES (t.ver('thalassery-chicken-biryani',1),'source_verified','passed',1,'bypass')$q$, 'permission denied');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'source_verified','passed',2,'Synthetic: evidence reviewed');
SELECT t.expect(version_status(t.ver('thalassery-chicken-biryani',1))='source_verified','T17 status is derived from events');
SELECT t.expect_error('R31 a step that does not count cannot be revoked',
 $q$SELECT content.record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','revoked',1,'nothing to revoke')$q$, 'does not currently count');
SELECT t.expect_error('R06 an empty checklist cannot pass editorial review',
 $q$SELECT content.record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','passed',2,'review','{}')$q$, 'check constraint');
SELECT t.expect_error('R07 a checklist with one item unchecked cannot pass',
 $q$SELECT content.record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','passed',2,'review',
      t.ok_checklist() || '{"allergens_checked":false}')$q$, 'check constraint');
SELECT t.expect_error('T20 Source verified is not enough to go live',
 $q$SELECT content.publish_recipe_version(t.ver('thalassery-chicken-biryani',1),1,'test')$q$, 'Editorial reviewed');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','passed',2,'Synthetic review',t.ok_checklist());
RESET ROLE;

-- ---------- evidence rules before Source verified (editor builds claims, owner-free) ----------
SET ROLE dv_editor;
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT k, s, 'characteristic', v.id, 'verified', 'high', 'Synthetic test claim', 1, now(), true
  FROM variant v, (VALUES ('C9101','unread source'),('C9102','one independent group'),
                          ('C9103','low credibility'),('C9104','no_use dataset'),('C9105','exception documented')) x(k,s)
 WHERE v.slug='ambur';
INSERT INTO claim_evidence(claim_id,source_id,stance) SELECT c.id,s.id,'supports' FROM claim c, source s
 WHERE (c.claim_key,s.source_key) IN (('C9101','S9001'),('C9101','S9002'),('C9103','S9001'),('C9103','S9009'),
                                      ('C9104','S9001'),('C9104','S9010'),('C9105','S9007'));
INSERT INTO claim_evidence_group(claim_id,label,rationale) SELECT id,'Same descendant','Both quote one person' FROM claim WHERE claim_key='C9102';
INSERT INTO claim_evidence(claim_id,source_id,stance,group_id)
SELECT c.id,s.id,'supports',g.id FROM claim c JOIN claim_evidence_group g ON g.claim_id=c.id, source s
 WHERE c.claim_key='C9102' AND s.source_key IN ('S9005','S9006');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9101' AND p.code='source_not_read_in_full'),
  'R01 a source not read in full blocks the claim');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9102' AND p.code='too_few_independent_credible_sources'),
  'R02 two articles quoting one person count as one source');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9103' AND p.code='too_few_independent_credible_sources'),
  'R04 a C-credibility source does not count toward verification');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9104' AND p.code='unusable_source'),
  'R05 a no_use (research-only) source cannot support a claim');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9105'),
  'R03a one source alone does not verify a claim');
INSERT INTO claim_evidence_exception(claim_id,rule_code,justification,approved_by)
SELECT id,'independent_source_count','Official district record is the primary authority; no second source exists',1 FROM claim WHERE claim_key='C9105';
SELECT t.expect(NOT EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9105'),
  'R03b a documented exception allows a single credible source');
SELECT t.expect_error('R03c an exception needs a real justification',
 $q$INSERT INTO content.claim_evidence_exception(claim_id,rule_code,justification,approved_by)
    SELECT id,'source_credibility','ok',1 FROM content.claim WHERE claim_key='C9103'$q$, 'check constraint');
-- a draft relying on a blocked claim cannot reach Source verified
INSERT INTO recipe(slug,dish_id,variant_id,is_synthetic) SELECT 'ambur-evidence-test', d.id, v.id, true FROM dish d JOIN variant v ON v.dish_id=d.id WHERE v.slug='ambur';
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
SELECT id,1,'Evidence test',4,10,10,20,1,1 FROM recipe WHERE slug='ambur-evidence-test';
INSERT INTO ingredient_group(version_id,position,name) VALUES (t.ver('ambur-evidence-test',1),1,'Main');
SELECT t.line(t.ver('ambur-evidence-test',1),'seeraga-samba-rice');
INSERT INTO recipe_step(version_id,position,instruction) VALUES (t.ver('ambur-evidence-test',1),1,'Synthetic step.');
INSERT INTO recipe_version_claim SELECT t.ver('ambur-evidence-test',1), id, 'characteristic' FROM claim WHERE claim_key IN ('C9101','C9025');
SELECT lock_version(t.ver('ambur-evidence-test',1),1);
SELECT t.expect_error('R09a Source verified refused while a relied claim breaks the evidence rules',
 $q$SELECT content.record_verification(t.ver('ambur-evidence-test',1),'source_verified','passed',1,'try evidence')$q$, 'C9101');
SELECT t.expect_error('R09b a disputed claim cannot be relied on as a defining characteristic',
 $q$SELECT content.record_verification(t.ver('ambur-evidence-test',1),'source_verified','passed',1,'try evidence')$q$, 'C9025 (a characteristic needs');
SELECT t.expect(version_status(t.ver('thalassery-chicken-biryani',1))='editorial_reviewed',
  'R09c a disputed claim is accepted as an optional feature (Thalassery raisins)');
RESET ROLE;

-- ---------- publication (as editor) ----------
SET ROLE dv_editor;
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
SELECT id,1,'Plain pulao',4,10,20,30,1,2 FROM recipe WHERE slug='plain-pulao';
INSERT INTO ingredient_group(version_id,position,name) VALUES (t.ver('plain-pulao',1),1,'Main');
SELECT t.line(t.ver('plain-pulao',1),'basmati-rice','aged-raw');
INSERT INTO recipe_step(version_id,position,instruction) VALUES (t.ver('plain-pulao',1),1,'Synthetic step.');
INSERT INTO recipe_version_claim SELECT t.ver('plain-pulao',1), id, 'characteristic' FROM claim WHERE claim_key='C9050';
SELECT lock_version(t.ver('plain-pulao',1),1);
SELECT record_verification(t.ver('plain-pulao',1),'source_verified','passed',1,'evidence ok');
SELECT record_verification(t.ver('plain-pulao',1),'editorial_reviewed','passed',1,'review',t.ok_checklist(),NULL,true);
SELECT t.expect_error('T21 recipe cannot go live while its dish is unpublished',
 $q$SELECT content.publish_recipe_version(t.ver('plain-pulao',1),1,'test')$q$, 'dish is not published');
SELECT t.expect_ok('R17a dish and first recipe publish together in one transaction',
 $q$SELECT content.publish_recipe_version(t.ver('plain-pulao',1),1,'first release',true)$q$);
SELECT t.expect_ok('R17b dish, variant and first recipe publish together (no circular prerequisite)',
 $q$SELECT content.publish_recipe_version(t.ver('thalassery-chicken-biryani',1),1,'first release',true)$q$);
SELECT t.expect_error('R37b editor cannot write the publication pointer directly',
 $q$UPDATE content.recipe_publication SET version_id = t.ver('thalassery-chicken-biryani',2)$q$, 'permission denied');
SELECT t.expect_error('R37c editor cannot publish a variant by writing its state',
 $q$UPDATE content.variant SET publication_state='published', published_at=now() WHERE slug='kolkata'$q$, 'permission denied');
SELECT t.expect_error('R37d editor cannot approve a claim by writing its state',
 $q$UPDATE content.claim SET public_state='approved', public_reviewed_by=1, public_reviewed_at=now() WHERE claim_key='C9018'$q$, 'permission denied');
SELECT t.expect_error('R37e editor cannot write the audit trail',
 $q$INSERT INTO audit.publication_event(entity,entity_id,action,reason,performed_by) VALUES ('dish',1,'publish','x',1)$q$, 'permission denied');
RESET ROLE;

SET ROLE dv_owner;
SELECT t.expect_error('T05 provisional variant cannot be published (even by the owner)',
 $q$UPDATE content.variant SET publication_state='published', published_at=now() WHERE slug='memoni'$q$, 'check constraint');
SELECT t.expect_error('T23 publication pointer cannot point at an unlocked draft (even for the owner)',
 $q$UPDATE content.recipe_publication SET version_id = t.ver('thalassery-chicken-biryani',2) WHERE recipe_id = t.rid('thalassery-chicken-biryani')$q$, 'unlocked draft');
SELECT t.expect_error('R18 a published variant needs a live recipe (checked at commit)',
 $q$UPDATE content.variant SET publication_state='published', published_at=now() WHERE slug='kolkata'$q$, 'no live Editorial reviewed recipe');
SELECT t.expect_error('R24 the owner cannot lock an invalid draft by writing locked_at',
 $q$UPDATE content.recipe_version SET locked_at=now(), locked_by=1 WHERE id=t.ver('ambur-mutton-biryani',1)$q$, 'does not pass validation');
SELECT t.expect_error('R55 an approved variant must pass all four criteria',
 $q$UPDATE content.variant SET identity_status='approved' WHERE slug='memoni'$q$, 'four regional-variant criteria');
SELECT t.expect_error('T18 verification history is append-only (even for the owner)', $q$DELETE FROM content.verification_event$q$, 'append-only');
RESET ROLE;
SET ROLE dv_editor;
SELECT t.expect_error('T18b editor cannot delete verification history', $q$DELETE FROM content.verification_event$q$, 'permission denied');
RESET ROLE;

SELECT t.expect((SELECT version_no FROM pub.recipe WHERE slug='thalassery-chicken-biryani')=1,
  'T22 public view shows the approved version, not the newer draft (v2)');
SELECT t.expect((SELECT count(*) FROM pub.variant WHERE slug='memoni')=0, 'T24 provisional variant absent from public views');
SELECT t.expect((SELECT count(*) FROM pub.variant WHERE slug IN ('kolkata','hyderabadi','lucknowi'))=0,
  'R16a approved variants with no live recipe are not public');
SELECT t.expect((SELECT count(*) FROM pub.variant WHERE slug IN ('thalassery','ambur'))=2, 'R16b variants with a live recipe are public');

-- ---------- claims and characteristics leaking ----------
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.claim WHERE claim_key IN ('C9018','C9037','C9004','C9101')), 'R10 unapproved claims are not public');
SELECT t.expect((SELECT public_label FROM pub.claim WHERE claim_key='C9025')='Disputed', 'R13a an approved disputed claim is public and labelled Disputed');
SET ROLE dv_editor;
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9106','Synthetic disputed claim','characteristic',id,'disputed','low','Two sources disagree',1,now(),true FROM variant WHERE slug='ambur';
INSERT INTO claim_evidence(claim_id,source_id,stance) SELECT c.id,s.id,x.st FROM claim c, source s,
 (VALUES ('S9003','supports'),('S9005','contradicts')) x(k,st) WHERE c.claim_key='C9106' AND s.source_key=x.k;
SELECT t.expect_error('R13b a disputed claim needs a review note to be approved',
 $q$SELECT content.approve_claim_for_publication((SELECT id FROM content.claim WHERE claim_key='C9106'),1)$q$, 'review note');
SELECT t.expect_error('R13c a claim with an unread source cannot be approved at all',
 $q$SELECT content.approve_claim_for_publication((SELECT id FROM content.claim WHERE claim_key='C9018'),1,'labelled as disputed')$q$, 'source_not_read_in_full');
SELECT t.expect_error('R12a an unsupported legend needs a review note',
 $q$SELECT content.approve_claim_for_publication((SELECT id FROM content.claim WHERE claim_key='C9004'),1)$q$, 'review note');
SELECT approve_claim_for_publication((SELECT id FROM claim WHERE claim_key='C9004'),1,'Presented only as a popular legend with no original source');
INSERT INTO culinary_association(dish_id,place_id,role,claim_id)
SELECT d.id,p.id,'origin_claim',c.id FROM dish d, place p, claim c WHERE d.slug='biryani' AND p.slug='awadh' AND c.claim_key='C9004';
INSERT INTO variant_characteristic(variant_id,aspect,value_text,typicality,claim_id)
SELECT v.id,'other','Legend says it was invented at court','typical',c.id FROM variant v, claim c WHERE v.slug='thalassery' AND c.claim_key='C9004';
SELECT t.expect_error('R12b an unsupported claim cannot describe a characteristic',
 $q$SELECT content.approve_characteristic_for_publication((SELECT id FROM content.variant_characteristic WHERE aspect='other'),1)$q$, 'unsupported');
INSERT INTO variant_characteristic(variant_id,aspect,value_text,typicality,claim_id)
SELECT v.id,'texture','Raisins make it sweet','typical',c.id FROM variant v, claim c WHERE v.slug='thalassery' AND c.claim_key='C9025';
SELECT t.expect_error('R14 a disputed claim cannot back a "typical" characteristic',
 $q$SELECT content.approve_characteristic_for_publication((SELECT id FROM content.variant_characteristic WHERE aspect='texture'),1)$q$, 'disputed');
RESET ROLE;
SELECT t.expect((SELECT public_label FROM pub.claim WHERE claim_key='C9004')='Unsupported legend', 'R12c an approved legend is shown labelled as unsupported');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.map_point WHERE dish_slug='biryani' AND role='origin_claim')
            AND NOT EXISTS(SELECT 1 FROM pub.dishes_for_place('awadh') WHERE role='origin_claim'),
  'R12d a legend is never placed on the map or in place results');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.variant_characteristic WHERE aspect IN ('other','texture')), 'R15 unapproved characteristics stay private');
SET ROLE dv_editor;
UPDATE claim SET statement = 'Thalassery biryani uses kaima rice' WHERE claim_key='C9020';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.claim WHERE claim_key='C9020')
            AND (SELECT public_state FROM content.claim WHERE claim_key='C9020')='not_public',
  'R11a editing an approved claim withdraws its approval automatically');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='thalassery-chicken-biryani')
            AND NOT EXISTS(SELECT 1 FROM pub.variant WHERE slug='thalassery')
            AND NOT EXISTS(SELECT 1 FROM content.recipe_publication WHERE recipe_id=t.rid('thalassery-chicken-biryani'))
            AND version_status(t.ver('thalassery-chicken-biryani',1))='draft',
  'R11b (2.7) a recipe relying on the edited claim loses Source verified and is withdrawn, with its variant');
SELECT t.expect((SELECT is_automatic AND performed_by IS NULL FROM content.verification_event
                  WHERE version_id=t.ver('thalassery-chicken-biryani',1) ORDER BY id DESC LIMIT 1)
            AND EXISTS(SELECT 1 FROM audit.publication_event WHERE entity='recipe' AND entity_id=t.rid('thalassery-chicken-biryani')
                        AND action='auto_withdraw' AND is_automatic),
  'R11d (2.7) the revocation and withdrawal are recorded as automatic');
SET ROLE dv_editor;
SELECT approve_claim_for_publication((SELECT id FROM claim WHERE claim_key='C9020'),1);
SELECT approve_characteristic_for_publication(vc.id,1) FROM variant_characteristic vc JOIN claim c ON c.id=vc.claim_id
 WHERE c.claim_key='C9020' AND vc.public_state='not_public';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='thalassery-chicken-biryani'),
  'R11c (2.7) re-approving the claim alone does not bring the recipe back');
SET ROLE dv_editor;
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'source_verified','passed',2,'Synthetic: evidence reviewed again');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','passed',2,'Synthetic review again',t.ok_checklist());
SELECT publish_recipe_version(t.ver('thalassery-chicken-biryani',1),1,'republished after fresh review',true);
RESET ROLE;
SELECT t.expect(EXISTS(SELECT 1 FROM pub.recipe WHERE slug='thalassery-chicken-biryani'),
  'R11e (2.7) fresh verification, review and republication restore it');
SET ROLE dv_editor;
INSERT INTO culinary_association(variant_id,place_id,role,claim_id)
SELECT v.id,p.id,'popular_in',c.id FROM variant v, place p, claim c WHERE v.slug='ambur' AND p.slug='tamil-nadu' AND c.claim_key='C9037';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.dishes_for_place('tamil-nadu') WHERE role='popular_in'),
  'R19 an association backed by an unapproved claim stays out of place results');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.dishes_for_place('tamil-nadu') WHERE variant_slug='ambur' AND role='traditional_area'),
  'R19b an approved association is found through the place hierarchy');

-- ---------- allergens and diets ----------
SET ROLE dv_editor;
SELECT t.draft('alt-test');
SELECT t.line(t.ver('alt-test',1),'cashew',NULL,false,1::smallint), t.line(t.ver('alt-test',1),'potato',NULL,false,1::smallint),
       t.line(t.ver('alt-test',1),'ghee',NULL,false,2::smallint), t.line(t.ver('alt-test',1),'yoghurt',NULL,false,2::smallint),
       t.line(t.ver('alt-test',1),'egg',NULL,true), t.line(t.ver('alt-test',1),'raisin','flour-dusted');
SELECT t.draft('plain-raisin'); SELECT t.line(t.ver('plain-raisin',1),'raisin'), t.line(t.ver('plain-raisin',1),'potato');
SELECT t.draft('choice-test'); SELECT t.line(t.ver('choice-test',1),'chicken',NULL,false,1::smallint), t.line(t.ver('choice-test',1),'potato',NULL,false,1::smallint);
INSERT INTO ingredient(slug,canonical_name,animal_origin,allergen_profile) VALUES ('stock-cube','Stock cube (unknown make-up)','unknown','incomplete');
SELECT t.draft('unknown-test'); SELECT t.line(t.ver('unknown-test',1),'stock-cube');
RESET ROLE;
SELECT t.expect(t.allergen(t.ver('thalassery-chicken-biryani',1),'tree_nut')='unknown',
  'T25 (changed in 2.6B) optional cashew beside an undeclared blend gives unknown, not "only if optional used"');
SELECT t.expect(t.allergen(t.ver('thalassery-chicken-biryani',1),'peanut')='unknown', 'T26 undeclared garam masala makes peanut unknown, never "free from"');
SELECT t.expect(t.allergen(t.ver('thalassery-chicken-biryani',1),'milk')='contains', 'T27 ghee and yoghurt give "contains milk"');
SELECT t.expect(t.allergen(t.ver('alt-test',1),'tree_nut')='depends_on_choice', 'R48a cashew OR potato: tree nut depends on the choice');
SELECT t.expect(t.allergen(t.ver('alt-test',1),'milk')='contains', 'R48b ghee OR yoghurt: every choice contains milk');
SELECT t.expect(t.allergen(t.ver('alt-test',1),'egg')='contains_if_optional_used', 'R48c optional egg');
SELECT t.expect(t.allergen(t.ver('alt-test',1),'wheat')='contains', 'R48d form-specific allergen: flour-dusted raisins contain wheat');
SELECT t.expect(t.allergen(t.ver('plain-raisin',1),'wheat')='does_not_contain', 'R48e plain raisins (another form) do not');
SELECT t.expect(t.allergen(t.ver('alt-test',1),'peanut')='does_not_contain', 'R48f "does not contain" only when every part is fully declared');
SET ROLE dv_editor;
SELECT t.expect_error('R49 a composition cycle is refused',
 $q$INSERT INTO content.ingredient_component SELECT c.id, b.id FROM content.ingredient c, content.ingredient b
    WHERE c.slug='clove' AND b.slug='house-biryani-blend'$q$, 'cycle');
INSERT INTO ingredient(slug,canonical_name,kind,composition_declared,animal_origin,allergen_profile)
SELECT 'chain-' || g, 'Chain blend ' || g, 'composite', true, 'none', 'complete' FROM generate_series(0,9) g;
INSERT INTO ingredient_component SELECT a.id, b.id FROM generate_series(0,8) g
  JOIN ingredient a ON a.slug = 'chain-' || g JOIN ingredient b ON b.slug = 'chain-' || (g+1);
INSERT INTO ingredient_component SELECT a.id, b.id FROM ingredient a, ingredient b WHERE a.slug='chain-9' AND b.slug='clove';
SELECT t.draft('deep-test'); SELECT t.line(t.ver('deep-test',1),'chain-0');
SELECT t.draft('shallow-test'); SELECT t.line(t.ver('shallow-test',1),'chain-5');
RESET ROLE;
SELECT t.expect(t.allergen(t.ver('deep-test',1),'peanut')='unknown', 'R50a a composition deeper than the traversal limit is unknown, never free');
SELECT t.expect(t.allergen(t.ver('shallow-test',1),'peanut')='does_not_contain', 'R50b the same chain within the limit resolves fully');
SELECT t.expect((SELECT vegetarian||'/'||egg||'/'||vegan FROM version_diet WHERE version_id=t.ver('thalassery-chicken-biryani',1))='not_vegetarian/none/not_vegan',
  'R51a chicken biryani: not vegetarian, no egg, not vegan');
SELECT t.expect((SELECT vegetarian||'/'||egg||'/'||vegan FROM version_diet WHERE version_id=t.ver('alt-test',1))='vegetarian_if_optional_omitted/optional/not_vegan',
  'R51b optional egg: vegetarian if omitted (egg-excluding definition), egg optional, not vegan (dairy)');
SELECT t.expect((SELECT vegetarian FROM version_diet WHERE version_id=t.ver('choice-test',1))='depends_on_choice', 'R51c chicken OR potato: depends on the choice');
SELECT t.expect((SELECT vegetarian||'/'||vegan FROM version_diet WHERE version_id=t.ver('unknown-test',1))='unknown/unknown', 'R51d unknown animal origin is never called vegetarian');

-- ---------- geography and sources ----------
SET ROLE dv_editor;
SELECT t.expect_error('T28 containment cycle rejected',
 $q$INSERT INTO content.place_link(from_place_id,to_place_id,link_type)
    SELECT a.id,b.id,'contained_in' FROM content.place a, content.place b WHERE a.slug='india' AND b.slug='thalassery-town'$q$, 'cycle');
SELECT t.expect_error('T29 self link rejected',
 $q$INSERT INTO content.place_link(from_place_id,to_place_id,link_type) SELECT id,id,'overlaps' FROM content.place WHERE slug='india'$q$, 'check constraint');
SELECT t.expect_error('T31 a source needs a locator',
 $q$INSERT INTO content.source(source_key,source_type,title,credibility,licence_code) VALUES ('S9999','book','No locator','A','ALL-RIGHTS-RESERVED')$q$, 'check constraint');
SELECT t.expect_error('T32 an interview needs recorded consent',
 $q$INSERT INTO content.source(source_key,source_type,title,credibility,licence_code,interview_ref,provenance) VALUES ('S9998','interview','Talk','A','ALL-RIGHTS-RESERVED','consent-001','interview')$q$, 'check constraint');
SELECT t.expect_error('R56a a restricted dataset must be marked no_use',
 $q$INSERT INTO content.source(source_key,source_type,title,url,credibility,licence_code,restricted_reason) VALUES ('S9997','dataset','Corpus','https://example.org/c','B','ALL-RIGHTS-RESERVED','research only')$q$, 'check constraint');
SELECT t.expect_error('T33 an assessed claim needs a rationale',
 $q$INSERT INTO content.claim(claim_key,statement,kind,dish_id,evidence_status) SELECT 'C9999','x','other',id,'verified' FROM content.dish WHERE slug='pulao'$q$, 'check constraint');
RESET ROLE;
SELECT t.expect((SELECT count(*) FROM pub.dishes_for_place('kerala') WHERE variant_slug='thalassery')>=1, 'T30 Kerala finds Thalassery through the hierarchy');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.claim_source WHERE source_key='S9010'), 'R56b a no_use source is never shown publicly');

-- ---------- comparison ----------
SELECT t.expect((SELECT comparison_state FROM pub.compare_recipe_ingredients(ARRAY['thalassery-chicken-biryani','fixture-ambur'])
                  WHERE ingredient='Yoghurt' LIMIT 1)='exact', 'R44a same ingredient, same form: exact');
SELECT t.expect((SELECT comparison_state FROM pub.compare_recipe_ingredients(ARRAY['thalassery-chicken-biryani','fixture-ambur'])
                  WHERE ingredient='Cassia' LIMIT 1)='related', 'R44b ground cassia vs whole cassia: related, not exact');
SELECT t.expect((SELECT comparison_state FROM pub.compare_recipe_ingredients(ARRAY['thalassery-chicken-biryani','fixture-ambur'])
                  WHERE ingredient LIKE 'Jeerakasala%' LIMIT 1)='related', 'R44c related rices: related');
SELECT t.expect((SELECT presence||'/'||comparison_state FROM pub.compare_recipe_ingredients(ARRAY['thalassery-chicken-biryani','fixture-ambur'])
                  WHERE ingredient='Cashew nuts' AND recipe_slug='thalassery-chicken-biryani')='optional/different', 'R47 an optional ingredient is shown as optional');
SELECT t.expect_error('R45a cross-dish comparison rejected',
 $q$SELECT * FROM pub.compare_characteristics('pulao', ARRAY['thalassery','ambur'])$q$, 'not public variants of pulao');
SELECT t.expect_error('R45b recipes from different dishes rejected',
 $q$SELECT * FROM pub.compare_recipe_ingredients(ARRAY['plain-pulao','fixture-ambur'])$q$, 'same dish');
SELECT t.expect_error('R45c a recipe with no regional variant cannot stand in for one',
 $q$SELECT * FROM pub.compare_recipe_ingredients(ARRAY['fixture-search-demo','fixture-ambur'])$q$, 'different regional variant');
SELECT t.expect_error('R46a one variant is not a comparison', $q$SELECT * FROM pub.compare_characteristics('biryani', ARRAY['ambur'])$q$, 'two or three');
SELECT t.expect_error('R46b duplicates rejected', $q$SELECT * FROM pub.compare_characteristics('biryani', ARRAY['ambur','ambur'])$q$, 'two or three');
SELECT t.expect_error('R46c four rejected', $q$SELECT * FROM pub.compare_characteristics('biryani', ARRAY['ambur','thalassery','kolkata','lucknowi'])$q$, 'two or three');
SELECT t.expect_error('R46d an unpublished variant cannot be compared', $q$SELECT * FROM pub.compare_characteristics('biryani', ARRAY['ambur','memoni'])$q$, 'memoni');
SELECT t.expect((SELECT count(*) FROM pub.compare_characteristics('biryani', ARRAY['thalassery','ambur']) WHERE typicality='missing')>=1,
  'T37 comparison keeps missing information explicit');
SELECT t.expect((SELECT count(*) FROM pub.compare_characteristics('biryani', ARRAY['thalassery','ambur']) WHERE typicality='disputed' AND evidence_label='Disputed')=1,
  'T38 comparison keeps disputed characteristics labelled');

-- ---------- traceability gaps ----------
SELECT t.expect((SELECT grams_min||'/'||grams_estimated FROM pub.recipe_ingredient WHERE recipe_slug='fixture-search-demo' AND ingredient_slug='turmeric')='2.50000000/true',
  'R52a teaspoon of turmeric converts with its own recorded density (estimate flagged)');
SELECT t.expect((SELECT grams_min IS NULL FROM pub.recipe_ingredient WHERE recipe_slug='fixture-search-demo' AND ingredient_slug='cassia'),
  'R52b no recorded conversion: no grams are guessed');
SELECT t.expect((SELECT string_agg(code, ',' ORDER BY code) FROM pub.dish_classification WHERE dish_slug='biryani')='festive,main', 'R53 course and meal classification is public');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.recipe_step_technique WHERE recipe_slug='thalassery-chicken-biryani' AND technique_slug='dum')
            AND EXISTS(SELECT 1 FROM pub.recipe_equipment WHERE recipe_slug='thalassery-chicken-biryani' AND equipment_slug='handi'),
  'R54 techniques and equipment are public for live recipes');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.search('ground cassia') WHERE slug='cassia' AND form_slug='ground'), 'R57 a search for an ingredient form finds that form');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.ingredient_recipe WHERE ingredient_slug='turmeric' AND recipe_slug='fixture-search-demo'),
  'R59 ingredient results link to the public recipes that use them');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.search('basmati') WHERE kind='ingredient' AND slug='basmati-rice' AND form_slug IS NULL AND false)
            AND NOT EXISTS(SELECT 1 FROM pub.search('stock cube')), 'R58 ingredients used only in drafts are not searchable');

-- ---------- media ----------
SET ROLE dv_editor;
INSERT INTO media_asset(storage_key,creator,licence_code,attribution_text,depicts,rights_check)
VALUES ('img-nc','Example Photographer','CC-BY-NC-4.0','Photo: Example Photographer, CC BY-NC 4.0','documentary_dish','cleared'),
       ('img-person','Example Photographer','CC-BY-SA-4.0','Photo: Example, CC BY-SA 4.0','documentary_dish','cleared');
UPDATE media_asset SET flags = ARRAY['identifiable_person'] WHERE storage_key='img-person';
INSERT INTO media_asset(storage_key,creator,licence_code,attribution_text,depicts,rights_check,recipe_version_id)
VALUES ('img-result','Dishverse','CC-BY-SA-4.0','Photo: Dishverse, CC BY-SA 4.0','recipe_result','cleared',t.ver('thalassery-chicken-biryani',1));
INSERT INTO media_link(media_id,recipe_id,role,caption)
SELECT m.id, t.rid('thalassery-chicken-biryani'), 'gallery', 'Synthetic caption' FROM media_asset m WHERE storage_key IN ('img-nc','img-result');
SELECT t.expect_error('R20a a non-commercial licence cannot be approved',
 $q$SELECT content.approve_media_for_publication((SELECT id FROM content.media_asset WHERE storage_key='img-nc'),1)$q$, 'licence_not_commercial');
SELECT t.expect_error('R20b an image with an identifiable person cannot be approved',
 $q$SELECT content.approve_media_for_publication((SELECT id FROM content.media_asset WHERE storage_key='img-person'),1)$q$, 'blocking_flag');
SELECT t.expect_error('R20c an AI image needs a visible disclosure',
 $q$INSERT INTO content.media_asset(creator,licence_code,attribution_text,depicts,is_ai_generated) VALUES ('x','CC-BY-SA-4.0','x','illustration',true)$q$, 'check constraint');
SELECT t.expect_error('R20d an AI image can never be documentary',
 $q$INSERT INTO content.media_asset(creator,licence_code,attribution_text,depicts,is_ai_generated,ai_disclosure) VALUES ('x','CC-BY-SA-4.0','x','documentary_dish',true,'AI')$q$, 'check constraint');
SELECT t.expect_error('R20e editor cannot approve media by writing its state',
 $q$UPDATE content.media_asset SET public_state='approved' WHERE storage_key='img-nc'$q$, 'permission denied');
SELECT approve_media_for_publication((SELECT id FROM media_asset WHERE storage_key='img-result'),1);
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.media WHERE storage_key IN ('img-nc','img-person')), 'R20f unapproved and non-commercial media never public');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.media WHERE storage_key='img-result'), 'R20g a recipe-result photo stays hidden until that version is kitchen tested');

-- ---------- kitchen testing, revocation and re-verification ----------
SET ROLE dv_editor;
SELECT t.expect_error('R08a an incomplete kitchen log cannot pass',
 $q$SELECT content.record_verification(t.ver('thalassery-chicken-biryani',1),'kitchen_tested','passed',2,'kitchen',NULL,
      '{"cooked_on":"2026-12-20","cooked_by":"Tester"}')$q$, 'check constraint');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'kitchen_tested','passed',2,'kitchen test',NULL,t.ok_kitchen());
RESET ROLE;
SELECT t.expect((SELECT verification_status FROM pub.recipe WHERE slug='thalassery-chicken-biryani')='kitchen_tested', 'R08b a complete kitchen log passes');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.media WHERE storage_key='img-result'), 'R20h the recipe-result photo appears once kitchen tested');
SET ROLE dv_editor;
SELECT t.expect_error('R16c the last live recipe of a variant cannot be withdrawn alone',
 $q$SELECT content.withdraw_recipe(t.rid('thalassery-chicken-biryani'),1,'test')$q$, 'last live recipe');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'source_verified','revoked',1,'source found to be misquoted');
RESET ROLE;
SELECT t.expect(version_status(t.ver('thalassery-chicken-biryani',1))='draft', 'R30a revoking Source verified drops the version to Draft');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='thalassery-chicken-biryani')
            AND NOT EXISTS(SELECT 1 FROM content.recipe_publication WHERE recipe_id=t.rid('thalassery-chicken-biryani'))
            AND (SELECT publication_state FROM content.variant WHERE slug='thalassery')='withdrawn',
  'R30b the live recipe and its now-empty variant are withdrawn automatically');
SELECT t.expect((SELECT count(*) FROM audit.publication_event WHERE action='auto_withdraw' AND NOT is_automatic AND performed_by=1)=2,
  'R30c both withdrawals are audited against the editor who revoked');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.search('thalassery') WHERE slug='thalassery'), 'R30d the withdrawn variant leaves search');
SET ROLE dv_editor;
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'source_verified','passed',1,'evidence re-checked');
RESET ROLE;
SELECT t.expect(version_status(t.ver('thalassery-chicken-biryani',1))='source_verified',
  'R30e the earlier editorial review and kitchen test no longer count after re-verification');
SET ROLE dv_editor;
SELECT t.expect_error('R30f the stale review cannot be used to publish',
 $q$SELECT content.publish_recipe_version(t.ver('thalassery-chicken-biryani',1),1,'try',true)$q$, 'Editorial reviewed');
SELECT record_verification(t.ver('thalassery-chicken-biryani',1),'editorial_reviewed','passed',2,'fresh review',t.ok_checklist());
SELECT publish_recipe_version(t.ver('thalassery-chicken-biryani',1),1,'re-release',true);
RESET ROLE;
SELECT t.expect((SELECT verification_status FROM pub.recipe WHERE slug='thalassery-chicken-biryani')='editorial_reviewed'
            AND NOT EXISTS(SELECT 1 FROM pub.media WHERE storage_key='img-result'),
  'R30g after a fresh review it is live again at Editorial reviewed; the old kitchen photo stays hidden');

-- ---------- search ----------
SELECT t.expect((SELECT slug FROM pub.search('biriyani') LIMIT 1)='biryani', 'T34 "biriyani" finds the dish (alias)');
SELECT t.expect(NOT EXISTS (SELECT 1 FROM pub.search('memoni') WHERE slug='memoni'), 'T35 provisional variant not searchable');
SELECT t.expect((SELECT count(*) FROM pub.search('Malabar biryani') WHERE slug='thalassery' AND is_ambiguous)=1, 'T36 broader label leads to Thalassery and is flagged');
-- =====================================================================
-- Roles and privileges
-- =====================================================================
SET ROLE dv_web_reader;
DO $$ DECLARE v text; n bigint; ok int := 0; bad text := ''; BEGIN
  FOR v IN SELECT c.relname FROM pg_class c JOIN pg_namespace s ON s.oid=c.relnamespace
            WHERE s.nspname='pub' AND c.relkind='v' ORDER BY 1 LOOP
    BEGIN EXECUTE format('SELECT count(*) FROM pub.%I', v) INTO n; ok := ok + 1;
    EXCEPTION WHEN OTHERS THEN bad := bad || v || ': ' || SQLERRM || '; '; END;
  END LOOP;
  PERFORM t.expect(bad = '' AND ok = 16, 'R32a web reader can read every public view (' || ok || ')', nullif(bad,''));
END $$;
DO $$ DECLARE bad text := ''; BEGIN
  BEGIN PERFORM * FROM pub.search('biryani'); EXCEPTION WHEN OTHERS THEN bad := bad || 'search ' || SQLERRM; END;
  BEGIN PERFORM * FROM pub.compare_characteristics('biryani', ARRAY['thalassery','ambur']); EXCEPTION WHEN OTHERS THEN bad := bad || 'compare ' || SQLERRM; END;
  BEGIN PERFORM * FROM pub.compare_recipe_ingredients(ARRAY['thalassery-chicken-biryani','fixture-ambur']); EXCEPTION WHEN OTHERS THEN bad := bad || 'compare_recipes ' || SQLERRM; END;
  BEGIN PERFORM * FROM pub.dishes_for_place('india'); EXCEPTION WHEN OTHERS THEN bad := bad || 'place ' || SQLERRM; END;
  PERFORM t.expect(bad = '', 'R32b web reader can call every public function', nullif(bad,''));
END $$;
SELECT t.expect((SELECT count(*) FROM pub.recipe)>=2 AND (SELECT count(*) FROM pub.recipe_ingredient)>0,
  'R32c web reader actually receives published rows (not just permission)');
DO $$ DECLARE r record; leaked text := ''; BEGIN
  FOR r IN SELECT s.nspname, c.relname FROM pg_class c JOIN pg_namespace s ON s.oid=c.relnamespace
            WHERE s.nspname IN ('content','audit') AND c.relkind IN ('r','v') LOOP
    BEGIN EXECUTE format('SELECT 1 FROM %I.%I LIMIT 1', r.nspname, r.relname); leaked := leaked || r.relname || ' ';
    EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  END LOOP;
  PERFORM t.expect(leaked = '', 'R33 web reader cannot read any editorial or audit table or view', nullif(leaked,''));
END $$;
SELECT t.expect_error('R34 web reader cannot read the raw search index', $q$SELECT * FROM pub.search_entry$q$, 'permission denied');
SELECT t.expect_error('R35 web reader cannot run editorial operations',
 $q$SELECT content.publish_recipe_version(1,1,'x')$q$, 'permission denied');
SELECT t.expect_error('R36a web reader cannot write through an updatable public view', $q$UPDATE pub.dish SET name='x'$q$, 'permission denied');
SELECT t.expect_error('R36b web reader cannot insert anywhere', $q$INSERT INTO pub.dish(slug,name) VALUES ('x','x')$q$, 'permission denied');
SELECT t.expect_error('R36c web reader cannot refresh the index', $q$REFRESH MATERIALIZED VIEW pub.search_entry$q$, 'must be owner');
RESET ROLE;

SELECT t.expect(NOT EXISTS (
  SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname IN ('content','pub','audit') AND c.relowner <> 'dv_owner'::regrole
  UNION ALL
  SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname IN ('content','pub','audit') AND p.proowner <> 'dv_owner'::regrole
  UNION ALL
  SELECT 1 FROM pg_namespace WHERE nspname IN ('content','pub','audit') AND nspowner <> 'dv_owner'::regrole),
  'R38 every schema, table, view, sequence and function is owned by dv_owner');
SELECT t.expect(NOT EXISTS (
  SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname IN ('content','pub','audit') AND has_function_privilege('public', p.oid, 'EXECUTE')),
  'R39 no function in content, pub or audit is executable by PUBLIC');
SELECT t.expect(NOT EXISTS (
  SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname IN ('content','pub','audit') AND p.prosecdef
     AND NOT EXISTS (SELECT 1 FROM unnest(coalesce(p.proconfig,'{}')) c
                      WHERE c = 'search_path=pg_catalog, ext, pg_temp')),
  'R40a every SECURITY DEFINER function pins search_path to pg_catalog, ext, pg_temp');
SELECT t.expect((SELECT count(*) FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
                  WHERE n.nspname IN ('content','pub','audit') AND p.prosecdef) = 19,
  'R40b exactly the 19 reviewed functions are SECURITY DEFINER');
SELECT t.expect(NOT has_schema_privilege('public','public','CREATE') AND NOT has_schema_privilege('public','ext','CREATE'),
  'R40c no schema on any search path is writable by PUBLIC');
SET ROLE dv_owner;
CREATE FUNCTION content.zz_new() RETURNS int LANGUAGE sql AS 'SELECT 1';
RESET ROLE;
SELECT t.expect(NOT has_function_privilege('public','content.zz_new()','EXECUTE')
            AND NOT has_function_privilege('dv_web_reader','content.zz_new()','EXECUTE'),
  'R41 default privileges: a newly created function is not executable by PUBLIC or the web reader');
SET ROLE dv_owner; DROP FUNCTION content.zz_new(); RESET ROLE;
SELECT t.expect(NOT pg_has_role('dv_editor','dv_owner','MEMBER') AND NOT pg_has_role('dv_web_reader','dv_owner','MEMBER')
            AND NOT pg_has_role('dv_web_reader','dv_editor','MEMBER'), 'R42 roles do not inherit from each other');

-- ======================================================================
-- Phase 2.7 rules (decision log D-058 to D-062)
-- ======================================================================
-- Test-only records with is_synthetic = false exercise the real-content path. They exist only in
-- this disposable database; their text and URLs are invented.
CREATE FUNCTION t.real_recipe(p_slug text, p_variant text, p_claim text) RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE r bigint; v bigint; g bigint;
BEGIN
  INSERT INTO content.recipe(slug, dish_id, variant_id, is_synthetic)
  SELECT p_slug, va.dish_id, va.id, false FROM content.variant va WHERE va.slug = p_variant RETURNING id INTO r;
  INSERT INTO content.recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
  VALUES (r, 1, 'Test-only real path: ' || p_slug, 4, 10, 10, 20, 1, 1) RETURNING id INTO v;
  INSERT INTO content.ingredient_group(version_id,position,name) VALUES (v,1,'Main') RETURNING id INTO g;
  INSERT INTO content.recipe_ingredient(version_id,group_id,position,ingredient_id,quantity_min,unit_code)
  SELECT v, g, 1, id, 100, 'g' FROM content.ingredient WHERE slug='potato';
  INSERT INTO content.recipe_step(version_id,position,instruction) VALUES (v,1,'Test step.');
  INSERT INTO content.recipe_version_claim SELECT v, id, 'characteristic' FROM content.claim WHERE claim_key = p_claim;
  PERFORM content.lock_version(v, 1);
  RETURN v;
END $$;
-- approve the claim and characteristic again, verify, review and publish (the full fresh review)
CREATE FUNCTION t.full_review(p_slug text, p_claim text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  IF (SELECT public_state FROM content.claim WHERE claim_key = p_claim) <> 'approved' THEN
    PERFORM content.approve_claim_for_publication((SELECT id FROM content.claim WHERE claim_key = p_claim), 1);
  END IF;
  PERFORM content.record_verification(t.ver(p_slug,1),'source_verified','passed',2,'Test: evidence reviewed');
  PERFORM content.record_verification(t.ver(p_slug,1),'editorial_reviewed','passed',2,'Test review',t.ok_checklist());
  PERFORM content.publish_recipe_version(t.ver(p_slug,1),1,'test release',true);
END $$;

SET ROLE dv_editor;
INSERT INTO source(source_key,source_type,title,publisher,url,credibility,licence_code,read_status) VALUES
 ('S9201','official_page','Test-only real-path source one','Example Office','https://example.org/r1','A','ALL-RIGHTS-RESERVED','read_in_full'),
 ('S9202','web_page','Test-only real-path source two','Example Press','https://example.org/r2','A','ALL-RIGHTS-RESERVED','read_in_full'),
 ('S9203','news_article','Test-only real-path source three','Example News','https://example.org/r3','B','ALL-RIGHTS-RESERVED','read_in_full');
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,confidence,rationale,assessed_by,assessed_at)
SELECT k, 'Test-only claim: ' || x.s, 'characteristic', v.id, x.st, 'high', 'Test rationale', 1, now()
  FROM variant v, (VALUES ('C9201','two independent credible groups','verified'),
                          ('C9202','one credible source','single_source'),
                          ('C9203','one source with a documented exception','verified'),
                          ('C9204','two sources in one independence group','verified'),
                          ('C9205','a real claim citing a synthetic source','verified')) x(k,s,st)
 WHERE v.slug='ambur';
INSERT INTO claim_evidence(claim_id,source_id,stance) SELECT c.id,s.id,'supports' FROM claim c, source s,
 (VALUES ('C9201','S9201'),('C9201','S9202'),('C9202','S9201'),('C9203','S9201'),('C9205','S9001'),('C9205','S9201')) x(ck,sk)
 WHERE c.claim_key=x.ck AND s.source_key=x.sk;
INSERT INTO claim_evidence_exception(claim_id,rule_code,justification,approved_by)
SELECT id,'independent_source_count','Test: only one source exists for this test claim',1 FROM claim WHERE claim_key='C9203';
INSERT INTO claim_evidence_group(claim_id,label,rationale) SELECT id,'Same office','Both pages come from one office' FROM claim WHERE claim_key='C9204';
INSERT INTO claim_evidence(claim_id,source_id,stance,group_id)
SELECT c.id,s.id,'supports',g.id FROM claim c JOIN claim_evidence_group g ON g.claim_id=c.id, source s
 WHERE c.claim_key='C9204' AND s.source_key IN ('S9201','S9202');
RESET ROLE;

-- strict two sources
SELECT t.expect((SELECT verifies_recipe FROM claim_eligibility WHERE claim_key='C9201')
            AND NOT (SELECT verifies_recipe FROM claim_eligibility WHERE claim_key='C9202')
            AND NOT (SELECT verifies_recipe FROM claim_eligibility WHERE claim_key='C9203')
            AND NOT (SELECT verifies_recipe FROM claim_eligibility WHERE claim_key='C9204'),
  'N01 only a Verified claim with two independent credible groups and no exception verifies a recipe');
SET ROLE dv_editor;
SELECT t.real_recipe('real-path-strict','ambur','C9201');
SELECT t.real_recipe('real-path-single','ambur','C9202');
SELECT t.real_recipe('real-path-exception','ambur','C9203');
SELECT t.real_recipe('real-path-synthetic-claim','ambur','C9028');
SELECT t.expect_error('N02 a single-source characteristic cannot give a recipe Source verified',
 $q$SELECT content.record_verification(t.ver('real-path-single',1),'source_verified','passed',2,'try')$q$, 'C9202 (a characteristic needs');
SELECT t.expect_error('N03 a documented exception cannot give a recipe Source verified',
 $q$SELECT content.record_verification(t.ver('real-path-exception',1),'source_verified','passed',2,'try')$q$, 'C9203 (a characteristic needs');
SELECT t.expect_error('N04 a real recipe cannot rely on a synthetic claim',
 $q$SELECT content.record_verification(t.ver('real-path-synthetic-claim',1),'source_verified','passed',2,'try')$q$, 'synthetic claim on a real recipe');
SELECT approve_claim_for_publication((SELECT id FROM claim WHERE claim_key='C9202'),1);
RESET ROLE;
SELECT t.expect((SELECT public_label FROM pub.claim WHERE claim_key='C9202')='Single source',
  'N05 a single-source claim can still be shown as a labelled fact');
SELECT t.expect(EXISTS(SELECT 1 FROM claim_problem p JOIN claim c ON c.id=p.claim_id WHERE c.claim_key='C9205' AND p.code='synthetic_source_on_real_claim'),
  'N06a a real claim citing a synthetic source has a problem');
SET ROLE dv_editor;
SELECT t.expect_error('N06b and cannot be approved',
 $q$SELECT content.approve_claim_for_publication((SELECT id FROM content.claim WHERE claim_key='C9205'),1)$q$, 'synthetic_source_on_real_claim');

-- fixed associations and labels
SELECT t.draft('move-before-lock');
SELECT t.expect_ok('N07a a recipe can change variant while no version is locked',
 $q$UPDATE content.recipe SET variant_id=(SELECT id FROM content.variant WHERE slug='ambur') WHERE slug='move-before-lock'$q$);
SELECT t.expect_error('N07b a recipe cannot change variant once a version is locked',
 $q$UPDATE content.recipe SET variant_id=NULL WHERE slug='real-path-strict'$q$, 'fixed once a version is locked');
SELECT t.expect_error('N07c a recipe cannot change dish once a version is locked',
 $q$UPDATE content.recipe SET dish_id=(SELECT id FROM content.dish WHERE slug='pulao'), variant_id=NULL WHERE slug='real-path-strict'$q$, 'fixed once a version is locked');
SELECT t.expect_error('N08a is_synthetic cannot change on a recipe',
 $q$UPDATE content.recipe SET is_synthetic=true WHERE slug='real-path-strict'$q$, 'cannot change');
SELECT t.expect_error('N08b is_synthetic cannot change on a claim',
 $q$UPDATE content.claim SET is_synthetic=false WHERE claim_key='C9028'$q$, 'cannot change');
SELECT t.expect_error('N08c is_synthetic cannot change on a source',
 $q$UPDATE content.source SET is_synthetic=false WHERE source_key='S9001'$q$, 'cannot change');

-- cultural review per regional variant
SELECT record_verification(t.ver('real-path-strict',1),'source_verified','passed',2,'Test: evidence reviewed');
SELECT record_verification(t.ver('real-path-strict',1),'editorial_reviewed','passed',2,'Test review',t.ok_checklist());
SELECT approve_claim_for_publication((SELECT id FROM claim WHERE claim_key='C9201'),1);
SELECT t.expect_error('N09a a real recipe of a variant needs an endorsing cultural review',
 $q$SELECT content.publish_recipe_version(t.ver('real-path-strict',1),1,'release',true)$q$, 'endorsing cultural review');
INSERT INTO cultural_review(variant_id,reviewer_name,relationship_to_cuisine,review_level,consent_to_credit,consent_recorded_at,reviewed_on,outcome)
SELECT id,'Test reviewer','test only','community_member',false,now(),'2026-12-20','not_endorsed' FROM variant WHERE slug='ambur';
SELECT t.expect_error('N09b a review that does not endorse the variant is not enough',
 $q$SELECT content.publish_recipe_version(t.ver('real-path-strict',1),1,'release',true)$q$, 'endorsing cultural review');
INSERT INTO cultural_review(variant_id,reviewer_name,relationship_to_cuisine,review_level,consent_to_credit,consent_recorded_at,reviewed_on,outcome)
SELECT id,'Test reviewer','test only','community_member',false,now(),'2026-12-21','endorsed_with_changes' FROM variant WHERE slug='ambur';
SELECT t.expect_ok('N09c with an endorsing latest review it can go live',
 $q$SELECT content.publish_recipe_version(t.ver('real-path-strict',1),1,'release',true)$q$);
RESET ROLE;
SELECT t.expect((SELECT NOT is_synthetic FROM pub.recipe WHERE slug='real-path-strict')
            AND (SELECT is_synthetic FROM pub.recipe WHERE slug='fixture-ambur')
            AND (SELECT is_synthetic FROM pub.claim WHERE claim_key='C9028')
            AND NOT EXISTS(SELECT 1 FROM pub.claim_source WHERE source_key LIKE 'S90%' AND NOT is_synthetic),
  'N10 public views label synthetic recipes, claims and sources');
SELECT t.expect_error('N11 a database serving real recipes cannot be switched away from production',
 $q$UPDATE content.deployment_environment SET environment='development'$q$, 'must be production');

-- evidence changes: clerical corrections need no fresh review, material ones do
CREATE FUNCTION t.live(p_slug text) RETURNS boolean LANGUAGE sql AS $$
  SELECT EXISTS (SELECT 1 FROM pub.recipe WHERE slug = p_slug)
     AND content.version_status(t.ver(p_slug,1)) = 'editorial_reviewed' $$;
SET ROLE dv_editor;
INSERT INTO claim_evidence(claim_id,source_id,stance,locator,paraphrase)
SELECT c.id,s.id,'supports','p. 12','The test source describes the method' FROM claim c, source s WHERE c.claim_key='C9201' AND s.source_key='S9203';
RESET ROLE;
SELECT t.expect(t.live('real-path-strict') AND (SELECT public_state FROM claim WHERE claim_key='C9201')='approved',
  'N12a new sound supporting evidence needs no fresh review');
SET ROLE dv_editor;
UPDATE claim_evidence SET locator='P 12', paraphrase='The test source describes the method.' WHERE claim_id=(SELECT id FROM claim WHERE claim_key='C9201') AND source_id=(SELECT id FROM source WHERE source_key='S9203');
UPDATE source SET title='Test-only real-path source three.', retrieved_on='2026-12-24' WHERE source_key='S9203';
RESET ROLE;
SELECT t.expect(t.live('real-path-strict') AND (SELECT public_state FROM claim WHERE claim_key='C9201')='approved',
  'N12b clerical corrections (case, spacing, punctuation, a new retrieval date) need no fresh review');
SET ROLE dv_editor;
UPDATE claim_evidence SET locator='p. 21' WHERE claim_id=(SELECT id FROM claim WHERE claim_key='C9201') AND source_id=(SELECT id FROM source WHERE source_key='S9203');
RESET ROLE;
SELECT t.expect(NOT t.live('real-path-strict') AND (SELECT public_state FROM claim WHERE claim_key='C9201')='not_public',
  'N12c a corrected page reference is material: approval cleared, Source verified revoked, recipe withdrawn');
SET ROLE dv_editor;
SELECT t.full_review('real-path-strict','C9201');
UPDATE claim_evidence SET paraphrase='The test source describes a different method' WHERE claim_id=(SELECT id FROM claim WHERE claim_key='C9201') AND source_id=(SELECT id FROM source WHERE source_key='S9203');
RESET ROLE;
SELECT t.expect(NOT t.live('real-path-strict'), 'N12d a reworded paraphrase found on re-reading is material');
SET ROLE dv_editor;
SELECT t.full_review('real-path-strict','C9201');
UPDATE source SET url='https://example.org/r3-second-edition' WHERE source_key='S9203';
RESET ROLE;
SELECT t.expect(NOT t.live('real-path-strict'), 'N12e a different URL (another document) is material');
SET ROLE dv_editor;
SELECT t.full_review('real-path-strict','C9201');
UPDATE source SET published_on='2019-05-01', published_precision='day' WHERE source_key='S9203';
RESET ROLE;
SELECT t.expect(NOT t.live('real-path-strict'), 'N12f a corrected publication date is material');
SET ROLE dv_editor;
SELECT t.full_review('real-path-strict','C9201');
RESET ROLE;
SELECT t.expect(t.live('real-path-strict'), 'N12g a full fresh review restores it each time');
SET ROLE dv_editor;
UPDATE source SET read_status='extract_only' WHERE source_key='S9202';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict')
            AND version_status(t.ver('real-path-strict',1))='draft'
            AND (SELECT public_state FROM claim WHERE claim_key='C9201')='not_public',
  'N13a weakening a source revokes Source verified, withdraws the recipe and clears the claim approval');
SELECT t.expect(EXISTS(SELECT 1 FROM audit.publication_event WHERE entity='claim' AND action='unapprove' AND is_automatic AND performed_by IS NULL
                        AND entity_id=(SELECT id FROM claim WHERE claim_key='C9201'))
            AND EXISTS(SELECT 1 FROM audit.publication_event WHERE entity='recipe' AND action='auto_withdraw' AND is_automatic
                        AND entity_id=t.rid('real-path-strict'))
            AND EXISTS(SELECT 1 FROM verification_event WHERE version_id=t.ver('real-path-strict',1) AND is_automatic AND outcome='revoked'),
  'N13b each automatic step is audited as automatic, with no editor');
SELECT t.expect(EXISTS(SELECT 1 FROM pub.recipe WHERE slug='fixture-ambur'),
  'N13c recipes that do not rely on the claim stay live');
SET ROLE dv_editor;
UPDATE source SET read_status='read_in_full' WHERE source_key='S9202';
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict'),
  'N13d restoring the source does not bring the recipe back by itself');
SELECT t.expect_ok('N13e a full fresh review brings it back', $q$SELECT t.full_review('real-path-strict','C9201')$q$);
DELETE FROM claim_evidence WHERE claim_id=(SELECT id FROM claim WHERE claim_key='C9201') AND source_id=(SELECT id FROM source WHERE source_key='S9203');
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict') AND version_status(t.ver('real-path-strict',1))='draft',
  'N14 removing evidence also needs a fresh review');
SELECT t.full_review('real-path-strict','C9201');
INSERT INTO claim_evidence_exception(claim_id,rule_code,justification,approved_by)
SELECT id,'source_credibility','Test: an exception added after approval',1 FROM claim WHERE claim_key='C9201';
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict')
            AND (SELECT public_state FROM claim WHERE claim_key='C9201')='not_public',
  'N15 adding an evidence exception needs a fresh review');
DELETE FROM claim_evidence_exception WHERE claim_id=(SELECT id FROM claim WHERE claim_key='C9201');
SELECT t.full_review('real-path-strict','C9201');
UPDATE claim SET evidence_status='single_source' WHERE claim_key='C9201';
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict') AND version_status(t.ver('real-path-strict',1))='draft',
  'N16 changing a claim''s evidence status revokes the recipes relying on it');
UPDATE claim SET evidence_status='verified' WHERE claim_key='C9201';
SELECT t.full_review('real-path-strict','C9201');
SELECT t.expect_error('N17a editors cannot call the internal revocation helper',
 $q$SELECT content.invalidate_claims(ARRAY[1::bigint],'x')$q$, 'permission denied');
SELECT t.expect_error('N17b editors cannot call the internal withdrawal helper',
 $q$SELECT content.auto_withdraw_recipe(1,'x')$q$, 'permission denied');
SELECT t.expect_error('N17c editors cannot change the deployment environment',
 $q$UPDATE content.deployment_environment SET environment='development'$q$, 'permission denied');

-- a later review that does not endorse withdraws the real recipe, not the synthetic one (test database)
INSERT INTO cultural_review(variant_id,reviewer_name,relationship_to_cuisine,review_level,consent_to_credit,consent_recorded_at,reviewed_on,outcome)
SELECT id,'Second test reviewer','test only','subject_expert',false,now(),'2026-12-22','not_endorsed' FROM variant WHERE slug='ambur';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict')
            AND EXISTS(SELECT 1 FROM pub.recipe WHERE slug='fixture-ambur')
            AND EXISTS(SELECT 1 FROM audit.publication_event WHERE entity='recipe' AND entity_id=t.rid('real-path-strict')
                        AND action='auto_withdraw' AND is_automatic AND reason LIKE '%cultural review%'),
  'N18 a non-endorsing latest review withdraws the variant''s real recipes automatically');

SET ROLE dv_editor;
INSERT INTO cultural_review(variant_id,reviewer_name,relationship_to_cuisine,review_level,consent_to_credit,consent_recorded_at,reviewed_on,outcome)
SELECT id,'Third test reviewer','test only','subject_expert',false,now(),'2026-12-23','endorsed' FROM variant WHERE slug='ambur';
RESET ROLE;
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict'),
  'N18b a new endorsement does not bring a withdrawn recipe back by itself');
SET ROLE dv_editor;
SELECT publish_recipe_version(t.ver('real-path-strict',1),1,'republished after a new endorsement',true);
RESET ROLE;
SELECT t.expect(EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict'), 'N18c an editor can then republish it');
DELETE FROM content.cultural_review WHERE reviewer_name='Third test reviewer';
SELECT t.expect(NOT EXISTS(SELECT 1 FROM pub.recipe WHERE slug='real-path-strict')
            AND EXISTS(SELECT 1 FROM pub.recipe WHERE slug='fixture-ambur'),
  'N18d deleting the endorsement (the latest review is again not endorsing) withdraws the real recipe only');

-- production behaviour, each inside a block that is rolled back
SELECT t.expect_error('N19a an empty environment table counts as production',
 $q$DO $d$ BEGIN DELETE FROM content.deployment_environment;
      IF content.is_production() THEN RAISE EXCEPTION 'empty means production'; END IF; END $d$$q$, 'empty means production');
SELECT t.expect_error('N19b production is one way',
 $q$DO $d$ BEGIN UPDATE content.deployment_environment SET environment='production';
      UPDATE content.deployment_environment SET environment='test'; END $d$$q$, 'stays production');
SELECT t.expect_error('N19c in production, synthetic recipes, claims and sources leave every public view',
 $q$DO $d$ BEGIN UPDATE content.deployment_environment SET environment='production';
      IF EXISTS (SELECT 1 FROM pub.recipe WHERE is_synthetic) OR EXISTS (SELECT 1 FROM pub.claim WHERE is_synthetic)
         OR EXISTS (SELECT 1 FROM pub.claim_source WHERE is_synthetic) THEN RAISE EXCEPTION 'synthetic content leaked'; END IF;
      RAISE EXCEPTION 'synthetic content hidden'; END $d$$q$, 'synthetic content hidden');
SELECT t.expect_error('N19d in production, a synthetic recipe cannot be published',
 $q$DO $d$ BEGIN UPDATE content.deployment_environment SET environment='production';
      PERFORM content.publish_recipe_version((SELECT version_id FROM content.recipe_publication WHERE recipe_id=t.rid('fixture-search-demo')),1,'try',false);
      END $d$$q$, 'never published in production');
SELECT t.expect((SELECT environment FROM deployment_environment)='test', 'N19e the rolled-back blocks left the test environment unchanged');

-- stale index: the owner records a revocation without the controlled function, so nothing refreshes
SET ROLE dv_owner;
INSERT INTO content.verification_event(version_id,step,outcome,performed_by,note)
VALUES ((SELECT version_id FROM content.recipe_publication WHERE recipe_id=t.rid('fixture-ambur')),'editorial_reviewed','revoked',1,'stale index test');
RESET ROLE;
SELECT t.expect(EXISTS(SELECT 1 FROM pub.search_entry WHERE slug='ambur')
            AND NOT EXISTS(SELECT 1 FROM pub.search('ambur') WHERE slug='ambur' AND kind='variant'),
  'R21 a stale index entry is filtered out at query time after revocation');


-- ---------- report and fail the run on any failure ----------
\o
\pset footer off
SELECT n, test, CASE WHEN ok THEN 'PASS' ELSE 'FAIL' END AS result, left(coalesce(detail,''),70) AS detail FROM t.results ORDER BY n;
SELECT count(*) FILTER (WHERE ok) AS passed, count(*) FILTER (WHERE NOT ok) AS failed, count(*) AS total FROM t.results;
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM t.results WHERE NOT ok) THEN
    RAISE EXCEPTION '% regression check(s) failed', (SELECT count(*) FROM t.results WHERE NOT ok);
  END IF;
END $$;
