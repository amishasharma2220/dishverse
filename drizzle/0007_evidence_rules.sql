-- Phase 2.7 evidence and publication rules (decisions of 24 December 2026, D-058 to D-062).
--   1. Deployment environment: synthetic content is never published in production.
--   2. Fixed associations: a recipe's dish and variant cannot change once a version is locked;
--      is_synthetic is set when a recipe, claim or source is created and never changes.
--   3. Strict evidence: a claim a recipe relies on as a characteristic verifies the recipe only when
--      it is Verified with two independent credible (A or B) source groups and no exception.
--      Single-source claims and documented exceptions stay usable as labelled facts.
--   4. Evidence changes: when evidence that an approval rested on changes, the claim and its
--      characteristics lose approval, versions relying on the claim lose Source verified
--      automatically, and live recipes leave the site until they are reviewed again.
--   5. Cultural review: a real recipe of a regional variant (and any recipe in production) goes
--      live only while the variant's latest cultural review endorses it.
--      A clerical correction (same letters and digits, only case, spacing or punctuation differ)
--      needs no fresh review; any other change to a page reference, paraphrase or citation does.
-- Runs as dv_owner inside the migration transaction.
SET LOCAL search_path = content, ext, pg_catalog;

-- ======================================================================
-- 1. Deployment environment
-- ======================================================================
-- No row means production. Views inline this expression instead of calling the function,
-- because the web reader has no EXECUTE on content functions.
CREATE FUNCTION content.is_production() RETURNS boolean
LANGUAGE sql STABLE AS $$
  SELECT coalesce((SELECT environment FROM content.deployment_environment), 'production') = 'production'
$$;

CREATE FUNCTION content.guard_deployment_environment() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP IN ('UPDATE','DELETE') AND OLD.environment = 'production' THEN
    RAISE EXCEPTION 'this database is production and stays production';
  END IF;
  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  -- a database already serving real recipes is production, whatever anyone types
  IF NEW.environment <> 'production' AND EXISTS (
       SELECT 1 FROM content.recipe_publication p JOIN content.recipe r ON r.id = p.recipe_id WHERE NOT r.is_synthetic) THEN
    RAISE EXCEPTION 'real recipes are live here, so the environment must be production';
  END IF;
  NEW.set_at := now();
  RETURN NEW;
END $$;
CREATE TRIGGER one_way BEFORE INSERT OR UPDATE OR DELETE ON content.deployment_environment
  FOR EACH ROW EXECUTE FUNCTION content.guard_deployment_environment();
CREATE TRIGGER audit AFTER INSERT OR UPDATE OR DELETE ON content.deployment_environment
  FOR EACH ROW EXECUTE FUNCTION audit.log_change();

-- ======================================================================
-- 2. Fixed columns
-- ======================================================================
CREATE FUNCTION content.guard_fixed_columns() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.is_synthetic IS DISTINCT FROM OLD.is_synthetic THEN
    RAISE EXCEPTION '%: is_synthetic is set when the row is created and cannot change; create a new row instead', TG_TABLE_NAME;
  END IF;
  -- separate IF: the expression below is only valid for recipe rows (source has no dish_id)
  IF TG_TABLE_NAME = 'recipe' THEN
    IF (NEW.dish_id, NEW.variant_id) IS DISTINCT FROM (OLD.dish_id, OLD.variant_id) THEN
      -- hold the versions so a version cannot be locked while the association is being changed
      PERFORM 1 FROM content.recipe_version WHERE recipe_id = OLD.id FOR SHARE;
      IF EXISTS (SELECT 1 FROM content.recipe_version WHERE recipe_id = OLD.id AND locked_at IS NOT NULL) THEN
        RAISE EXCEPTION 'recipe %: its dish and variant are fixed once a version is locked; create a new recipe instead', OLD.slug;
      END IF;
    END IF;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER b_fixed_columns BEFORE UPDATE ON content.recipe FOR EACH ROW EXECUTE FUNCTION content.guard_fixed_columns();
CREATE TRIGGER b_fixed_columns BEFORE UPDATE ON content.claim  FOR EACH ROW EXECUTE FUNCTION content.guard_fixed_columns();
CREATE TRIGGER b_fixed_columns BEFORE UPDATE ON content.source FOR EACH ROW EXECUTE FUNCTION content.guard_fixed_columns();

-- ======================================================================
-- 3. Strict evidence and synthetic separation
-- ======================================================================
-- Independent credible support counted with no exception applied.
CREATE VIEW content.claim_strength AS
SELECT c.id AS claim_id,
       count(DISTINCT coalesce('g' || e.group_id, 's' || e.source_id))
         FILTER (WHERE e.stance = 'supports' AND s.credibility IN ('A','B') AND s.read_status = 'read_in_full'
                   AND s.permitted_use <> 'no_use' AND s.replaced_by IS NULL) AS credible_groups,
       EXISTS (SELECT 1 FROM content.claim_evidence_exception x WHERE x.claim_id = c.id) AS has_exception,
       coalesce(bool_or(s.is_synthetic), false) AS cites_synthetic
  FROM content.claim c
  LEFT JOIN content.claim_evidence e ON e.claim_id = c.id
  LEFT JOIN content.source s ON s.id = e.source_id
 GROUP BY c.id;

-- the 2.6B problems plus one: a real claim may not rest on an invented source
CREATE OR REPLACE VIEW content.claim_problem AS
WITH ev AS (
  SELECT e.claim_id, e.stance, e.source_id, e.group_id, s.read_status, s.credibility,
         (s.permitted_use <> 'no_use' AND s.replaced_by IS NULL) AS usable
    FROM content.claim_evidence e JOIN content.source s ON s.id = e.source_id
),
agg AS (
  SELECT c.id AS claim_id, c.evidence_status,
    count(ev.claim_id) AS cited,
    count(*) FILTER (WHERE ev.read_status <> 'read_in_full') AS unread,
    count(*) FILTER (WHERE ev.stance = 'supports' AND NOT ev.usable) AS unusable_support,
    count(DISTINCT coalesce('g' || ev.group_id, 's' || ev.source_id))
      FILTER (WHERE ev.stance = 'supports' AND ev.usable AND ev.credibility IN ('A','B')) AS credible_groups,
    count(DISTINCT coalesce('g' || ev.group_id, 's' || ev.source_id))
      FILTER (WHERE ev.stance = 'supports' AND ev.usable) AS any_groups,
    count(*) FILTER (WHERE ev.stance IN ('contradicts','qualifies') AND ev.usable) AS against,
    bool_or(x.rule_code = 'independent_source_count') AS exc_count,
    bool_or(x.rule_code = 'source_credibility') AS exc_cred
  FROM content.claim c
  LEFT JOIN ev ON ev.claim_id = c.id
  LEFT JOIN content.claim_evidence_exception x ON x.claim_id = c.id
  GROUP BY c.id, c.evidence_status
),
n AS (
  SELECT agg.*,
    CASE WHEN coalesce(exc_cred, false) THEN any_groups ELSE credible_groups END AS counted,
    CASE WHEN coalesce(exc_count, false) THEN 1 ELSE 2 END AS needed
  FROM agg
)
SELECT claim_id, 'unassessed'::text AS code, 'the claim has not been assessed by an editor'::text AS message
  FROM n WHERE evidence_status = 'unassessed'
UNION ALL
SELECT claim_id, 'source_not_read_in_full', unread || ' cited source(s) not read in full'
  FROM n WHERE unread > 0
UNION ALL
SELECT claim_id, 'unusable_source', 'a supporting source is marked no_use or has been replaced'
  FROM n WHERE unusable_support > 0
UNION ALL
SELECT claim_id, 'too_few_independent_credible_sources',
       format('verified needs %s independent credible source group(s); found %s', needed, counted)
  FROM n WHERE evidence_status = 'verified' AND counted < needed
UNION ALL
SELECT claim_id, 'no_credible_source', 'single_source needs one credible (A or B) supporting source'
  FROM n WHERE evidence_status = 'single_source' AND counted < 1
UNION ALL
SELECT claim_id, 'dispute_not_documented', 'disputed needs at least one supporting and one contradicting source'
  FROM n WHERE evidence_status = 'disputed' AND (any_groups < 1 OR against < 1)
UNION ALL
SELECT claim_id, 'legend_not_documented', 'unsupported needs the repetitions that were checked to be cited'
  FROM n WHERE evidence_status = 'unsupported' AND cited < 1
UNION ALL
SELECT c.id, 'synthetic_source_on_real_claim', 'a real claim cites a synthetic source'
  FROM content.claim c JOIN content.claim_strength k ON k.claim_id = c.id
 WHERE NOT c.is_synthetic AND k.cites_synthetic;

-- New columns at the end: verifies_recipe (the strict two-source test) and is_synthetic.
-- public_ok now also refuses synthetic claims in a production database.
CREATE OR REPLACE VIEW content.claim_eligibility AS
WITH pc AS (SELECT claim_id, count(*) AS n FROM content.claim_problem GROUP BY claim_id),
e AS (
  SELECT c.id AS claim_id, c.claim_key, c.kind, c.evidence_status, c.public_state, c.public_review_note,
         c.is_synthetic, pc.n IS NULL AS evidence_ok
    FROM content.claim c LEFT JOIN pc ON pc.claim_id = c.id
)
SELECT e.claim_id, e.claim_key, e.evidence_status, e.public_state, e.evidence_ok,
       e.evidence_ok AND e.evidence_status IN ('verified','single_source') AS usable_as_characteristic,
       e.evidence_ok AND e.evidence_status IN ('verified','single_source','disputed') AS usable_as_optional_feature,
       (e.public_state = 'approved' AND e.evidence_ok
         AND (e.evidence_status NOT IN ('disputed','unsupported') OR e.public_review_note IS NOT NULL)
         AND (e.evidence_status <> 'unsupported' OR e.kind IN ('origin','historical','naming'))
         AND (NOT e.is_synthetic
              OR coalesce((SELECT environment FROM content.deployment_environment), 'production') <> 'production')) AS public_ok,
       CASE e.evidence_status WHEN 'verified' THEN 'Verified' WHEN 'single_source' THEN 'Single source'
            WHEN 'disputed' THEN 'Disputed' WHEN 'unsupported' THEN 'Unsupported legend' END AS public_label,
       (e.evidence_ok AND e.evidence_status = 'verified' AND k.credible_groups >= 2 AND NOT k.has_exception) AS verifies_recipe,
       e.is_synthetic
  FROM e JOIN content.claim_strength k ON k.claim_id = e.claim_id;

-- Claims a version relies on that would stop it being verified or published.
CREATE FUNCTION content.version_claim_problems(p_version bigint) RETURNS text
LANGUAGE sql STABLE AS $$
  SELECT string_agg(x.claim_key || ' (' || x.why || ')', ', ' ORDER BY x.claim_key)
    FROM (
      SELECT e.claim_key,
             CASE WHEN e.is_synthetic AND NOT r.is_synthetic THEN 'synthetic claim on a real recipe'
                  WHEN rc.reliance = 'characteristic' AND NOT e.verifies_recipe
                    THEN 'a characteristic needs Verified with two independent credible sources and no exception'
                  WHEN rc.reliance <> 'characteristic' AND NOT e.usable_as_optional_feature
                    THEN 'does not meet the evidence rules' END AS why
        FROM content.recipe_version_claim rc
        JOIN content.recipe_version v ON v.id = rc.version_id
        JOIN content.recipe r ON r.id = v.recipe_id
        JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
       WHERE rc.version_id = p_version) x
   WHERE x.why IS NOT NULL
$$;

-- The 2.6B order and revocation rules, with the strict evidence gate on Source verified.
CREATE OR REPLACE FUNCTION content.guard_verification() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE st record; bad text;
BEGIN
  IF NOT content.in_controlled_operation() THEN
    RAISE EXCEPTION 'record verification only through content.record_verification';
  END IF;
  PERFORM 1 FROM content.recipe_version WHERE id = NEW.version_id FOR UPDATE;
  SELECT * INTO st FROM content.version_state WHERE version_id = NEW.version_id;
  IF st.locked_at IS NULL THEN
    RAISE EXCEPTION 'only a locked version can be verified (version %)', NEW.version_id;
  END IF;
  IF NEW.outcome = 'passed' THEN
    IF content.status_rank(NEW.step) <> st.status_rank + 1 THEN
      RAISE EXCEPTION 'cannot record % now: the earlier steps must have passed and this step must not already count (current status %)',
        NEW.step, st.status;
    END IF;
    IF NEW.step = 'source_verified' THEN
      bad := content.version_claim_problems(NEW.version_id);
      IF bad IS NOT NULL THEN
        RAISE EXCEPTION 'Source verified refused: claims do not meet the evidence rules: %', bad;
      END IF;
    END IF;
  ELSIF NEW.outcome = 'revoked' AND st.status_rank < content.status_rank(NEW.step) THEN
    RAISE EXCEPTION 'cannot revoke %: it does not currently count (status %)', NEW.step, st.status;
  END IF;
  RETURN NEW;
END $$;

-- ======================================================================
-- 4. Cultural review status of a variant: its latest review decides
-- ======================================================================
CREATE VIEW content.variant_cultural_status AS
SELECT DISTINCT ON (variant_id) variant_id, id AS review_id, outcome,
       outcome IN ('endorsed','endorsed_with_changes') AS endorsed
  FROM content.cultural_review
 WHERE variant_id IS NOT NULL
 ORDER BY variant_id, reviewed_on DESC, id DESC;

-- ======================================================================
-- 5. Publication gate (2.6B rules plus strict evidence, synthetic and cultural review)
-- ======================================================================
CREATE OR REPLACE FUNCTION content.guard_recipe_publication() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE r record; bad text;
BEGIN
  IF NOT content.in_controlled_operation() THEN
    RAISE EXCEPTION 'publish only through content.publish_recipe_version';
  END IF;
  PERFORM 1 FROM content.recipe_version WHERE id = NEW.version_id FOR SHARE;
  SELECT s.locked_at, s.status, s.status_rank, d.publication_state AS dish_state, rc.is_synthetic,
         rc.variant_id, va.publication_state AS variant_state, va.identity_status AS variant_identity
    INTO r
    FROM content.version_state s
    JOIN content.recipe rc ON rc.id = s.recipe_id
    JOIN content.dish d ON d.id = rc.dish_id
    LEFT JOIN content.variant va ON va.id = rc.variant_id
   WHERE s.version_id = NEW.version_id;
  IF r.locked_at IS NULL THEN RAISE EXCEPTION 'cannot publish an unlocked draft'; END IF;
  IF r.status_rank < 2 THEN RAISE EXCEPTION 'only Editorial reviewed or higher can go live (status %)', r.status; END IF;
  IF r.is_synthetic AND content.is_production() THEN
    RAISE EXCEPTION 'synthetic recipes are never published in production';
  END IF;
  IF r.dish_state <> 'published' THEN RAISE EXCEPTION 'the dish is not published'; END IF;
  IF r.variant_id IS NOT NULL AND (r.variant_state <> 'published' OR r.variant_identity <> 'approved') THEN
    RAISE EXCEPTION 'the variant is provisional or unpublished';
  END IF;
  IF r.variant_id IS NOT NULL AND (NOT r.is_synthetic OR content.is_production())
     AND NOT EXISTS (SELECT 1 FROM content.variant_cultural_status WHERE variant_id = r.variant_id AND endorsed) THEN
    RAISE EXCEPTION 'the variant needs an endorsing cultural review (its latest review) before its recipes go live';
  END IF;
  bad := content.version_claim_problems(NEW.version_id);
  IF bad IS NOT NULL THEN RAISE EXCEPTION 'claims this recipe relies on do not meet the evidence rules: %', bad; END IF;
  SELECT string_agg(e.claim_key, ', ') INTO bad
    FROM content.recipe_version_claim rc JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
   WHERE rc.version_id = NEW.version_id AND NOT e.public_ok;
  IF bad IS NOT NULL THEN RAISE EXCEPTION 'claims this recipe relies on are not approved for publication: %', bad; END IF;
  RETURN NEW;
END $$;

-- ======================================================================
-- 6. Automatic revocation and withdrawal
-- ======================================================================
-- Withdraws a live recipe (and its variant if no live recipe remains). Recorded as automatic.
CREATE FUNCTION content.auto_withdraw_recipe(p_recipe bigint, p_reason text) RETURNS boolean
LANGUAGE plpgsql AS $$
DECLARE v_prev bigint; v_variant bigint;
BEGIN
  DELETE FROM content.recipe_publication WHERE recipe_id = p_recipe RETURNING version_id INTO v_prev;
  IF v_prev IS NULL THEN RETURN false; END IF;
  INSERT INTO audit.publication_event(entity, entity_id, action, previous_version_id, reason, performed_by, is_automatic)
  VALUES ('recipe', p_recipe, 'auto_withdraw', v_prev, p_reason, NULL, true);
  SELECT variant_id INTO v_variant FROM content.recipe WHERE id = p_recipe;
  IF v_variant IS NOT NULL AND NOT content.variant_has_live_recipe(v_variant)
     AND EXISTS (SELECT 1 FROM content.variant WHERE id = v_variant AND publication_state = 'published') THEN
    UPDATE content.variant SET publication_state = 'withdrawn' WHERE id = v_variant;
    INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by, is_automatic)
    VALUES ('variant', v_variant, 'auto_withdraw', 'no live recipe remains: ' || p_reason, NULL, true);
  END IF;
  RETURN true;
END $$;

-- Clears approvals that rested on the old evidence and revokes Source verified on versions relying
-- on the claims. Returns the number of changes made. Called only from the triggers below.
CREATE FUNCTION content.invalidate_claims(p_claims bigint[], p_reason text) RETURNS int
LANGUAGE plpgsql AS $$
DECLARE r record; n int := 0;
BEGIN
  FOR r IN SELECT id FROM content.claim WHERE id = ANY (p_claims) AND public_state = 'approved' ORDER BY id FOR UPDATE LOOP
    UPDATE content.claim SET public_state = 'not_public', public_reviewed_by = NULL, public_reviewed_at = NULL WHERE id = r.id;
    INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by, is_automatic)
    VALUES ('claim', r.id, 'unapprove', p_reason, NULL, true);
    n := n + 1;
  END LOOP;
  FOR r IN SELECT id FROM content.variant_characteristic WHERE claim_id = ANY (p_claims) AND public_state = 'approved'
            ORDER BY id FOR UPDATE LOOP
    UPDATE content.variant_characteristic SET public_state = 'not_public', public_reviewed_by = NULL, public_reviewed_at = NULL
     WHERE id = r.id;
    INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by, is_automatic)
    VALUES ('characteristic', r.id, 'unapprove', p_reason, NULL, true);
    n := n + 1;
  END LOOP;
  FOR r IN SELECT DISTINCT s.version_id, s.recipe_id
             FROM content.recipe_version_claim rc JOIN content.version_state s ON s.version_id = rc.version_id
            WHERE rc.claim_id = ANY (p_claims) AND s.status_rank >= 1
            ORDER BY s.version_id LOOP
    INSERT INTO content.verification_event(version_id, step, outcome, performed_by, is_automatic, note)
    VALUES (r.version_id, 'source_verified', 'revoked', NULL, true, 'automatic: ' || p_reason);
    n := n + 1;
    IF EXISTS (SELECT 1 FROM content.recipe_publication WHERE recipe_id = r.recipe_id AND version_id = r.version_id) THEN
      PERFORM content.auto_withdraw_recipe(r.recipe_id, 'Source verified revoked: ' || p_reason);
    END IF;
  END LOOP;
  IF n > 0 THEN PERFORM content.refresh_search(); END IF;
  RETURN n;
END $$;

-- A correction is clerical only when the two texts have the same letters and digits once case,
-- spacing and punctuation are ignored ("p.12" -> "p. 12"). Anything else ("p. 12" -> "p. 21",
-- a reworded paraphrase, a different URL) is a material change.
CREATE FUNCTION content.same_apart_from_formatting(a text, b text) RETURNS boolean
LANGUAGE sql IMMUTABLE AS $$
  SELECT lower(regexp_replace(coalesce(a, ''), '[^[:alnum:]]', '', 'g'))
       = lower(regexp_replace(coalesce(b, ''), '[^[:alnum:]]', '', 'g'))
$$;

-- Decides whether a change touches evidence an approval may rest on. Security definer (set in
-- the privileges migration), so it runs as the owner whoever made the change.
CREATE FUNCTION content.on_evidence_change() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE ids bigint[]; why text;
BEGIN
  IF TG_TABLE_NAME = 'claim_evidence' THEN
    IF TG_OP = 'INSERT' THEN
      -- new independent support for a sound claim takes nothing away; anything else needs fresh review
      IF NEW.stance = 'supports' AND NOT EXISTS (SELECT 1 FROM content.claim_problem WHERE claim_id = NEW.claim_id) THEN
        RETURN NULL;
      END IF;
      ids := ARRAY[NEW.claim_id];
      why := format('%s source added to claim evidence', NEW.stance);
    ELSIF TG_OP = 'DELETE' THEN
      ids := ARRAY[OLD.claim_id];
      why := 'a source was removed from the claim evidence';
    ELSE
      IF (NEW.claim_id, NEW.source_id, NEW.stance, NEW.group_id)
         IS NOT DISTINCT FROM (OLD.claim_id, OLD.source_id, OLD.stance, OLD.group_id)
         AND content.same_apart_from_formatting(NEW.locator, OLD.locator)
         AND content.same_apart_from_formatting(NEW.paraphrase, OLD.paraphrase) THEN
        RETURN NULL;                         -- clerical correction of the page reference or paraphrase
      END IF;
      ids := ARRAY[OLD.claim_id, NEW.claim_id];
      why := 'claim evidence changed (source, stance, independence group, page reference or paraphrase)';
    END IF;
  ELSIF TG_TABLE_NAME = 'claim_evidence_exception' THEN
    IF TG_OP = 'DELETE' THEN ids := ARRAY[OLD.claim_id]; ELSE ids := ARRAY[NEW.claim_id]; END IF;
    IF TG_OP = 'UPDATE' THEN ids := ids || OLD.claim_id; END IF;
    why := 'an evidence exception was ' || lower(TG_OP) || 'd';
  ELSIF TG_TABLE_NAME = 'source' THEN
    -- a weaker source, or a different document, invalidates what rested on it. Upgrades, a new
    -- retrieval date and clerical fixes to the citation do not.
    IF NOT ((NEW.credibility > OLD.credibility)                                   -- A < B < C < D
         OR (OLD.read_status = 'read_in_full' AND NEW.read_status <> 'read_in_full')
         OR (NEW.permitted_use = 'no_use' AND OLD.permitted_use <> 'no_use')
         OR (NEW.replaced_by IS DISTINCT FROM OLD.replaced_by AND NEW.replaced_by IS NOT NULL)
         OR (NEW.restricted_reason IS DISTINCT FROM OLD.restricted_reason AND NEW.restricted_reason IS NOT NULL)
         OR (NEW.source_type, NEW.published_on, NEW.published_precision)
              IS DISTINCT FROM (OLD.source_type, OLD.published_on, OLD.published_precision)
         OR NOT content.same_apart_from_formatting(NEW.title, OLD.title)
         OR NOT content.same_apart_from_formatting(NEW.author, OLD.author)
         OR NOT content.same_apart_from_formatting(NEW.publisher, OLD.publisher)
         OR NOT content.same_apart_from_formatting(NEW.url, OLD.url)
         OR NOT content.same_apart_from_formatting(NEW.doi, OLD.doi)
         OR NOT content.same_apart_from_formatting(NEW.isbn, OLD.isbn)
         OR NOT content.same_apart_from_formatting(NEW.archive_ref, OLD.archive_ref)
         OR NOT content.same_apart_from_formatting(NEW.interview_ref, OLD.interview_ref)) THEN
      RETURN NULL;
    END IF;
    SELECT array_agg(DISTINCT claim_id) INTO ids FROM content.claim_evidence WHERE source_id = NEW.id;
    why := format('source %s changed materially (weaker, or a different document, date or citation)', NEW.source_key);
  ELSIF TG_TABLE_NAME = 'claim' THEN
    IF (NEW.statement, NEW.kind, NEW.dish_id, NEW.variant_id, NEW.ingredient_id, NEW.place_id, NEW.community_id, NEW.evidence_status)
       IS NOT DISTINCT FROM
       (OLD.statement, OLD.kind, OLD.dish_id, OLD.variant_id, OLD.ingredient_id, OLD.place_id, OLD.community_id, OLD.evidence_status) THEN
      RETURN NULL;
    END IF;
    ids := ARRAY[NEW.id];
    why := format('claim %s changed (statement, kind, subject or evidence status)', NEW.claim_key);
  END IF;
  IF ids IS NOT NULL THEN PERFORM content.invalidate_claims(ids, why); END IF;
  RETURN NULL;
END $$;
-- claim_evidence_group needs no trigger: its claim cannot change while evidence points at it,
-- and deleting it sets group_id to NULL on the evidence, which fires the claim_evidence trigger.
CREATE TRIGGER evidence_changed AFTER INSERT OR UPDATE OR DELETE ON content.claim_evidence
  FOR EACH ROW EXECUTE FUNCTION content.on_evidence_change();
CREATE TRIGGER evidence_changed AFTER INSERT OR UPDATE OR DELETE ON content.claim_evidence_exception
  FOR EACH ROW EXECUTE FUNCTION content.on_evidence_change();
CREATE TRIGGER evidence_changed AFTER UPDATE ON content.source
  FOR EACH ROW EXECUTE FUNCTION content.on_evidence_change();
CREATE TRIGGER evidence_changed AFTER UPDATE ON content.claim
  FOR EACH ROW EXECUTE FUNCTION content.on_evidence_change();

-- A variant whose latest review no longer endorses it loses the live recipes that needed the review.
CREATE FUNCTION content.on_cultural_review_change() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v bigint; r record; n int := 0;
BEGIN
  FOREACH v IN ARRAY ARRAY[CASE WHEN TG_OP <> 'INSERT' THEN OLD.variant_id END,
                           CASE WHEN TG_OP <> 'DELETE' THEN NEW.variant_id END] LOOP
    CONTINUE WHEN v IS NULL;
    CONTINUE WHEN EXISTS (SELECT 1 FROM content.variant_cultural_status WHERE variant_id = v AND endorsed);
    FOR r IN SELECT rc.id FROM content.recipe rc JOIN content.recipe_publication p ON p.recipe_id = rc.id
              WHERE rc.variant_id = v AND (NOT rc.is_synthetic OR content.is_production())
              ORDER BY rc.id FOR UPDATE OF rc LOOP
      IF content.auto_withdraw_recipe(r.id, 'the variant''s latest cultural review does not endorse it') THEN n := n + 1; END IF;
    END LOOP;
  END LOOP;
  IF n > 0 THEN PERFORM content.refresh_search(); END IF;
  RETURN NULL;
END $$;
CREATE TRIGGER review_changed AFTER INSERT OR UPDATE OR DELETE ON content.cultural_review
  FOR EACH ROW EXECUTE FUNCTION content.on_cultural_review_change();

-- ======================================================================
-- 7. Live and public views (new columns at the end)
-- ======================================================================
CREATE OR REPLACE VIEW content.live_recipe AS
WITH claims_ok AS (
  SELECT rc.version_id,
         bool_and(e.public_ok AND (rc.reliance <> 'characteristic' OR e.verifies_recipe)
                  AND (NOT e.is_synthetic OR r.is_synthetic)) AS ok
    FROM content.recipe_version_claim rc
    JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
    JOIN content.recipe_version v ON v.id = rc.version_id
    JOIN content.recipe r ON r.id = v.recipe_id
   GROUP BY rc.version_id
),
env AS (SELECT coalesce((SELECT environment FROM content.deployment_environment), 'production') = 'production' AS prod)
SELECT p.recipe_id, p.version_id, r.dish_id, r.variant_id, s.status, p.published_at, r.is_synthetic
  FROM content.recipe_publication p
  JOIN content.recipe r ON r.id = p.recipe_id
  JOIN content.version_state s ON s.version_id = p.version_id
  CROSS JOIN env
  LEFT JOIN claims_ok co ON co.version_id = p.version_id
  LEFT JOIN content.variant_cultural_status cs ON cs.variant_id = r.variant_id
 WHERE s.status_rank >= 2 AND coalesce(co.ok, true)
   AND NOT (r.is_synthetic AND env.prod)
   AND (r.variant_id IS NULL OR (r.is_synthetic AND NOT env.prod) OR coalesce(cs.endorsed, false));

CREATE OR REPLACE VIEW pub.recipe WITH (security_barrier) AS
SELECT r.id, r.slug, d.slug AS dish_slug, pv.slug AS variant_slug, rv.id AS version_id, rv.version_no,
       rv.title, rv.intro, rv.yield_servings, rv.active_min, rv.cooking_min, rv.resting_min, rv.marinating_min,
       rv.total_min, rv.steps_overlap_note, rv.difficulty, rv.scale_min, rv.scale_max, rv.scale_note,
       rv.food_safety_note, lr.status AS verification_status, lr.published_at, lr.is_synthetic
  FROM content.live_recipe lr
  JOIN content.recipe_version rv ON rv.id = lr.version_id
  JOIN content.recipe r ON r.id = lr.recipe_id
  JOIN pub.dish d ON d.id = lr.dish_id
  LEFT JOIN pub.variant pv ON pv.id = lr.variant_id
 WHERE lr.variant_id IS NULL OR pv.id IS NOT NULL;

CREATE OR REPLACE VIEW pub.claim WITH (security_barrier) AS
SELECT c.claim_key, c.statement, c.kind, c.evidence_status, e.public_label, c.historical_status, c.confidence,
       c.public_review_note AS label_note, d.slug AS dish_slug, v.slug AS variant_slug, c.is_synthetic
  FROM content.claim c
  JOIN content.claim_eligibility e ON e.claim_id = c.id AND e.public_ok
  LEFT JOIN pub.dish d ON d.id = c.dish_id
  LEFT JOIN pub.variant v ON v.id = c.variant_id
 WHERE d.id IS NOT NULL OR v.id IS NOT NULL;

-- synthetic sources are never shown in production
CREATE OR REPLACE VIEW pub.claim_source WITH (security_barrier) AS
SELECT pc.claim_key, s.source_key, s.source_type, s.title, s.author, s.publisher, s.url, s.doi, s.isbn,
       s.archive_ref, s.published_on, s.published_precision, e.stance, e.locator, g.label AS independence_group,
       s.is_synthetic
  FROM pub.claim pc
  JOIN content.claim c ON c.claim_key = pc.claim_key
  JOIN content.claim_evidence e ON e.claim_id = c.id
  JOIN content.source s ON s.id = e.source_id
  LEFT JOIN content.claim_evidence_group g ON g.id = e.group_id
 WHERE s.permitted_use <> 'no_use'
   AND (NOT s.is_synthetic
        OR coalesce((SELECT environment FROM content.deployment_environment), 'production') <> 'production');
