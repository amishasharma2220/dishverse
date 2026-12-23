-- Dishverse Phase 2.6B design: integrity rules, controlled operations and derived state.
-- Runs as dv_owner. Not a migration.
SET search_path = content, ext, pg_catalog;

-- ======================================================================
-- 0. Controlled context
-- ======================================================================
-- A controlled operation is a SECURITY DEFINER function owned by the schema owner. Inside one,
-- current_user is the owner; editors are not members of that role and cannot become it.
-- This replaces the 2.6 custom setting (dishverse.metadata_correction), which any session could set.
CREATE FUNCTION content.in_controlled_operation() RETURNS boolean
LANGUAGE sql STABLE AS $$
  SELECT current_user::name = (SELECT r.rolname FROM pg_catalog.pg_namespace n
                                JOIN pg_catalog.pg_roles r ON r.oid = n.nspowner
                               WHERE n.nspname = 'content')
$$;

CREATE FUNCTION content.status_rank(s text) RETURNS int LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE s WHEN 'draft' THEN 0 WHEN 'source_verified' THEN 1
                WHEN 'editorial_reviewed' THEN 2 WHEN 'kitchen_tested' THEN 3 END $$;

-- ======================================================================
-- 1. Derived verification status
-- ======================================================================
-- A step counts only if its latest event passed AND it was recorded after the pass of the step
-- before it. Ordering uses the event id, because now() is identical inside one transaction.
-- So a revoked-then-repassed Source verified makes the older editorial review stale (2.6B).
CREATE VIEW content.version_state AS
WITH latest AS (
  SELECT DISTINCT ON (version_id, step) version_id, step, outcome, id
    FROM content.verification_event
   ORDER BY version_id, step, id DESC
),
p AS (
  SELECT v.id AS version_id, v.recipe_id, v.locked_at,
         max(l.id) FILTER (WHERE l.step = 'source_verified'    AND l.outcome = 'passed') AS sv,
         max(l.id) FILTER (WHERE l.step = 'editorial_reviewed' AND l.outcome = 'passed') AS er,
         max(l.id) FILTER (WHERE l.step = 'kitchen_tested'     AND l.outcome = 'passed') AS kt
    FROM content.recipe_version v
    LEFT JOIN latest l ON l.version_id = v.id
   GROUP BY v.id, v.recipe_id, v.locked_at
),
s AS (
  SELECT p.*,
    CASE WHEN locked_at IS NULL OR sv IS NULL THEN 'draft'
         WHEN er IS NULL OR er < sv THEN 'source_verified'
         WHEN kt IS NULL OR kt < er THEN 'editorial_reviewed'
         ELSE 'kitchen_tested' END AS status
    FROM p
)
SELECT version_id, recipe_id, locked_at, status,
       CASE status WHEN 'draft' THEN 0 WHEN 'source_verified' THEN 1
                   WHEN 'editorial_reviewed' THEN 2 ELSE 3 END AS status_rank
  FROM s;

CREATE FUNCTION content.version_status(p_version bigint) RETURNS text
LANGUAGE sql STABLE AS $$ SELECT status FROM content.version_state WHERE version_id = p_version $$;

-- ======================================================================
-- 2. Claim evidence checks and publication eligibility (2.6B)
-- ======================================================================
CREATE VIEW content.claim_problem AS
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
  FROM n WHERE evidence_status = 'unsupported' AND cited < 1;

CREATE VIEW content.claim_eligibility AS
WITH pc AS (SELECT claim_id, count(*) AS n FROM content.claim_problem GROUP BY claim_id),
e AS (
  SELECT c.id AS claim_id, c.claim_key, c.kind, c.evidence_status, c.public_state, c.public_review_note,
         pc.n IS NULL AS evidence_ok
    FROM content.claim c LEFT JOIN pc ON pc.claim_id = c.id
)
SELECT claim_id, claim_key, evidence_status, public_state, evidence_ok,
       evidence_ok AND evidence_status IN ('verified','single_source') AS usable_as_characteristic,
       evidence_ok AND evidence_status IN ('verified','single_source','disputed') AS usable_as_optional_feature,
       (public_state = 'approved' AND evidence_ok
         AND (evidence_status NOT IN ('disputed','unsupported') OR public_review_note IS NOT NULL)
         AND (evidence_status <> 'unsupported' OR kind IN ('origin','historical','naming'))) AS public_ok,
       CASE evidence_status WHEN 'verified' THEN 'Verified' WHEN 'single_source' THEN 'Single source'
            WHEN 'disputed' THEN 'Disputed' WHEN 'unsupported' THEN 'Unsupported legend' END AS public_label
  FROM e;

-- ======================================================================
-- 3. Guard publication and eligibility columns (dish, variant, claim, characteristic, media)
-- ======================================================================
CREATE FUNCTION content.guard_public_columns() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  o jsonb := CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END;
  n jsonb := to_jsonb(NEW);
  state_col text := CASE WHEN TG_TABLE_NAME IN ('dish','variant') THEN 'publication_state' ELSE 'public_state' END;
  watched text[] := CASE TG_TABLE_NAME
    WHEN 'claim' THEN ARRAY['statement','kind','dish_id','variant_id','ingredient_id','place_id','community_id',
                            'evidence_status','historical_status','confidence','rationale']
    WHEN 'variant_characteristic' THEN ARRAY['variant_id','aspect','ingredient_id','value_text','typicality','claim_id']
    WHEN 'media_asset' THEN ARRAY['storage_key','source_url','creator','licence_code','attribution_text','depicts',
                                  'is_ai_generated','ai_disclosure','recipe_version_id','rights_check','flags','is_edited','edit_note']
    ELSE ARRAY[]::text[] END;
  k text; changed boolean := false;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF n ->> state_col NOT IN ('draft','not_public') AND NOT content.in_controlled_operation() THEN
      RAISE EXCEPTION '%: new rows start unpublished; use the controlled publication functions', TG_TABLE_NAME;
    END IF;
    RETURN NEW;
  END IF;
  -- an approved claim, characteristic or media item that changes materially loses its approval
  IF o ->> state_col = 'approved' THEN
    FOREACH k IN ARRAY watched LOOP
      IF (o -> k) IS DISTINCT FROM (n -> k) THEN changed := true; END IF;
    END LOOP;
    IF changed AND n ->> state_col = 'approved' THEN
      NEW := jsonb_populate_record(NEW, jsonb_build_object(state_col, 'not_public',
                                   'public_reviewed_by', NULL, 'public_reviewed_at', NULL));
      -- recorded by the audit.change_log trigger on this table (editors cannot write audit tables)
      RETURN NEW;
    END IF;
  END IF;
  IF ((o -> state_col) IS DISTINCT FROM (n -> state_col)
      OR (TG_TABLE_NAME IN ('dish','variant') AND (o -> 'published_at') IS DISTINCT FROM (n -> 'published_at'))
      OR (TG_TABLE_NAME NOT IN ('dish','variant')
          AND ((o -> 'public_reviewed_by') IS DISTINCT FROM (n -> 'public_reviewed_by')
            OR (o -> 'public_reviewed_at') IS DISTINCT FROM (n -> 'public_reviewed_at'))))
     AND NOT content.in_controlled_operation() THEN
    RAISE EXCEPTION '%.%: change only through the controlled publication functions', TG_TABLE_NAME, state_col;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER a_guard_public BEFORE INSERT OR UPDATE ON content.dish
  FOR EACH ROW EXECUTE FUNCTION content.guard_public_columns();
CREATE TRIGGER a_guard_public BEFORE INSERT OR UPDATE ON content.variant
  FOR EACH ROW EXECUTE FUNCTION content.guard_public_columns();
CREATE TRIGGER a_guard_public BEFORE INSERT OR UPDATE ON content.claim
  FOR EACH ROW EXECUTE FUNCTION content.guard_public_columns();
CREATE TRIGGER a_guard_public BEFORE INSERT OR UPDATE ON content.variant_characteristic
  FOR EACH ROW EXECUTE FUNCTION content.guard_public_columns();
CREATE TRIGGER a_guard_public BEFORE INSERT OR UPDATE ON content.media_asset
  FOR EACH ROW EXECUTE FUNCTION content.guard_public_columns();

-- ======================================================================
-- 4. Regional variant criteria: an approved variant passes the four-part test (2.6B)
-- ======================================================================
CREATE FUNCTION content.check_variant_criteria() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_id bigint;
BEGIN
  IF TG_TABLE_NAME = 'variant' THEN v_id := NEW.id;
  ELSIF TG_OP = 'DELETE' THEN v_id := OLD.variant_id;
  ELSE v_id := NEW.variant_id; END IF;
  IF EXISTS (SELECT 1 FROM content.variant v WHERE v.id = v_id AND v.identity_status = 'approved')
     AND (SELECT count(*) FROM content.variant_criterion c
           WHERE c.variant_id = v_id AND c.result IN ('pass','partial')) < 4 THEN
    RAISE EXCEPTION 'variant % is approved but has not passed all four regional-variant criteria', v_id;
  END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER variant_criteria AFTER INSERT OR UPDATE OF identity_status ON content.variant
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION content.check_variant_criteria();
CREATE CONSTRAINT TRIGGER variant_criteria AFTER INSERT OR UPDATE OR DELETE ON content.variant_criterion
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION content.check_variant_criteria();

-- ======================================================================
-- 5. Editorial validation (blocks locking, not saving)
-- ======================================================================
CREATE FUNCTION content.validate_version(p_version bigint)
RETURNS TABLE (code text, message text) LANGUAGE sql STABLE AS $$
  SELECT 'no_ingredients', 'a version needs at least one ingredient line'
   WHERE NOT EXISTS (SELECT 1 FROM content.recipe_ingredient WHERE version_id = p_version)
  UNION ALL
  SELECT 'no_steps', 'a version needs at least one step'
   WHERE NOT EXISTS (SELECT 1 FROM content.recipe_step WHERE version_id = p_version)
  UNION ALL
  SELECT 'missing_yield_or_times', 'yield, active, cooking and total time are required'
    FROM content.recipe_version v WHERE v.id = p_version
     AND (v.yield_servings IS NULL OR v.active_min IS NULL OR v.cooking_min IS NULL OR v.total_min IS NULL)
  UNION ALL
  SELECT 'total_time_unexplained', 'total is shorter than the parts; explain the overlap'
    FROM content.recipe_version v WHERE v.id = p_version AND v.steps_overlap_note IS NULL
     AND v.total_min < coalesce(v.active_min,0)+coalesce(v.cooking_min,0)+coalesce(v.resting_min,0)+coalesce(v.marinating_min,0)
  UNION ALL
  SELECT 'missing_scaling', 'a safe scaling range is required'
    FROM content.recipe_version v WHERE v.id = p_version AND (v.scale_min IS NULL OR v.scale_max IS NULL)
  UNION ALL
  SELECT 'lonely_alternative', format('alternative set %s has only one line', ri.alternative_set)
    FROM content.recipe_ingredient ri WHERE ri.version_id = p_version AND ri.alternative_set IS NOT NULL
   GROUP BY ri.alternative_set HAVING count(*) < 2
  UNION ALL
  SELECT 'mixed_optional_alternative', format('alternative set %s mixes optional and required lines', ri.alternative_set)
    FROM content.recipe_ingredient ri WHERE ri.version_id = p_version AND ri.alternative_set IS NOT NULL
   GROUP BY ri.alternative_set HAVING count(DISTINCT ri.is_optional) > 1
  UNION ALL
  SELECT 'no_characteristic_claim', 'a version must list at least one characteristic claim it relies on'
   WHERE NOT EXISTS (SELECT 1 FROM content.recipe_version_claim WHERE version_id = p_version AND reliance = 'characteristic')
$$;

-- ======================================================================
-- 6. Immutable versions
-- ======================================================================
CREATE FUNCTION content.guard_locked_version() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.locked_at IS NOT NULL OR NEW.locked_by IS NOT NULL THEN
      RAISE EXCEPTION 'a version is created unlocked; lock it with content.lock_version';
    END IF;
    RETURN NEW;
  END IF;
  IF TG_OP = 'DELETE' THEN
    IF OLD.locked_at IS NOT NULL THEN
      RAISE EXCEPTION 'recipe version % is locked and cannot be deleted', OLD.id;
    END IF;
    RETURN OLD;
  END IF;
  IF NEW.recipe_id <> OLD.recipe_id OR NEW.version_no <> OLD.version_no THEN
    RAISE EXCEPTION 'a version cannot move to another recipe or change its number';
  END IF;
  IF OLD.locked_at IS NULL THEN
    IF NEW.locked_at IS NOT NULL OR NEW.locked_by IS NOT NULL THEN
      IF NOT content.in_controlled_operation() THEN
        RAISE EXCEPTION 'lock a version only through content.lock_version';
      END IF;
      IF EXISTS (SELECT 1 FROM content.validate_version(NEW.id)) THEN
        RAISE EXCEPTION 'version % does not pass validation and cannot be locked', NEW.id;
      END IF;
    END IF;
    RETURN NEW;
  END IF;
  -- locked: only a controlled correction may change the three non-material text columns
  IF content.in_controlled_operation()
     AND (to_jsonb(NEW) - ARRAY['title','intro','steps_overlap_note'])
         = (to_jsonb(OLD) - ARRAY['title','intro','steps_overlap_note']) THEN
    RETURN NEW;
  END IF;
  RAISE EXCEPTION 'recipe version % is locked; create a new version for material changes', OLD.id;
END $$;
CREATE TRIGGER recipe_version_immutable BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_version
  FOR EACH ROW EXECUTE FUNCTION content.guard_locked_version();

-- child rows: the version is checked before AND after the change, rows cannot move between
-- versions, and the version row is share-locked so a concurrent lock waits for the edit (2.6B)
CREATE FUNCTION content.guard_version_children() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_old bigint; v_new bigint; l_old timestamptz; l_new timestamptz;
BEGIN
  IF TG_TABLE_NAME = 'recipe_step_technique' THEN
    IF TG_OP <> 'INSERT' THEN SELECT s.version_id INTO v_old FROM content.recipe_step s WHERE s.id = OLD.step_id; END IF;
    IF TG_OP <> 'DELETE' THEN SELECT s.version_id INTO v_new FROM content.recipe_step s WHERE s.id = NEW.step_id; END IF;
  ELSE
    IF TG_OP <> 'INSERT' THEN v_old := OLD.version_id; END IF;
    IF TG_OP <> 'DELETE' THEN v_new := NEW.version_id; END IF;
  END IF;
  IF TG_OP = 'UPDATE' AND v_old IS DISTINCT FROM v_new THEN
    RAISE EXCEPTION '% rows cannot move between recipe versions', TG_TABLE_NAME;
  END IF;
  SELECT locked_at INTO l_old FROM content.recipe_version WHERE id = v_old FOR SHARE;
  SELECT locked_at INTO l_new FROM content.recipe_version WHERE id = v_new FOR SHARE;
  IF l_old IS NULL AND l_new IS NULL THEN
    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
  END IF;
  IF TG_OP = 'UPDATE' AND TG_TABLE_NAME = 'recipe_ingredient' AND content.in_controlled_operation()
     AND (to_jsonb(NEW) - 'note') = (to_jsonb(OLD) - 'note') THEN
    RETURN NEW;                                 -- audited note correction
  END IF;
  RAISE EXCEPTION '% belongs to locked recipe version %', TG_TABLE_NAME, coalesce(v_old, v_new);
END $$;
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.ingredient_group
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_ingredient
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_step
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_step_technique
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_version_equipment
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();
CREATE TRIGGER guard BEFORE INSERT OR UPDATE OR DELETE ON content.recipe_version_claim
  FOR EACH ROW EXECUTE FUNCTION content.guard_version_children();

-- ======================================================================
-- 7. Controlled operations (SECURITY DEFINER; see 06_privileges.sql)
-- ======================================================================
CREATE FUNCTION content.lock_version(p_version bigint, p_editor bigint) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v record; n int;
BEGIN
  -- take the row lock first: in-flight child edits finish, then validation sees them
  SELECT id, locked_at INTO v FROM content.recipe_version WHERE id = p_version FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'version % does not exist', p_version; END IF;
  IF v.locked_at IS NOT NULL THEN RAISE EXCEPTION 'version % is already locked', p_version; END IF;
  SELECT count(*) INTO n FROM content.validate_version(p_version);
  IF n > 0 THEN
    RAISE EXCEPTION 'version % has % validation problem(s); see content.validate_version', p_version, n;
  END IF;
  UPDATE content.recipe_version SET locked_at = now(), locked_by = p_editor WHERE id = p_version;
END $$;

CREATE FUNCTION content.correct_version_text(p_version bigint, p_column text, p_value text,
                                             p_reason text, p_editor bigint) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_old jsonb;
BEGIN
  IF p_column NOT IN ('title','intro','steps_overlap_note') THEN
    RAISE EXCEPTION 'column % is material; create a new version instead', p_column;
  END IF;
  IF p_reason IS NULL OR length(btrim(p_reason)) < 5 THEN RAISE EXCEPTION 'a correction needs a reason'; END IF;
  SELECT to_jsonb(v) INTO v_old FROM content.recipe_version v WHERE id = p_version FOR UPDATE;
  IF v_old IS NULL THEN RAISE EXCEPTION 'version % does not exist', p_version; END IF;
  EXECUTE format('UPDATE content.recipe_version SET %I = $1 WHERE id = $2', p_column) USING p_value, p_version;
  INSERT INTO audit.change_log(table_name, row_id, action, editor_id, reason, old_row, new_row)
  SELECT 'recipe_version', p_version, 'CORRECTION', p_editor, p_reason, v_old, to_jsonb(v)
    FROM content.recipe_version v WHERE id = p_version;
  PERFORM content.refresh_search();
END $$;

CREATE FUNCTION content.correct_ingredient_note(p_line bigint, p_note text, p_reason text, p_editor bigint) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_old jsonb;
BEGIN
  IF p_reason IS NULL OR length(btrim(p_reason)) < 5 THEN RAISE EXCEPTION 'a correction needs a reason'; END IF;
  SELECT to_jsonb(r) INTO v_old FROM content.recipe_ingredient r WHERE id = p_line FOR UPDATE;
  IF v_old IS NULL THEN RAISE EXCEPTION 'ingredient line % does not exist', p_line; END IF;
  UPDATE content.recipe_ingredient SET note = p_note WHERE id = p_line;
  INSERT INTO audit.change_log(table_name, row_id, action, editor_id, reason, old_row, new_row)
  SELECT 'recipe_ingredient', p_line, 'CORRECTION', p_editor, p_reason, v_old, to_jsonb(r)
    FROM content.recipe_ingredient r WHERE id = p_line;
END $$;

-- creating the next version copies content but never verification, reviews or publication
CREATE FUNCTION content.new_version_from(p_from bigint, p_change text) RETURNS bigint
LANGUAGE plpgsql AS $$
DECLARE v_new bigint; v_recipe bigint; g record; v_group bigint; s record; v_step bigint;
BEGIN
  SELECT recipe_id INTO v_recipe FROM content.recipe_version WHERE id = p_from;
  PERFORM 1 FROM content.recipe WHERE id = v_recipe FOR UPDATE;      -- serialise version numbering
  INSERT INTO content.recipe_version (recipe_id, version_no, based_on_version_id, title, intro, yield_servings,
         active_min, cooking_min, resting_min, marinating_min, total_min, steps_overlap_note, difficulty,
         scale_min, scale_max, scale_note, food_safety_note, change_summary)
  SELECT recipe_id, (SELECT max(version_no)+1 FROM content.recipe_version x WHERE x.recipe_id = v.recipe_id),
         id, title, intro, yield_servings, active_min, cooking_min, resting_min, marinating_min, total_min,
         steps_overlap_note, difficulty, scale_min, scale_max, scale_note, food_safety_note, p_change
    FROM content.recipe_version v WHERE id = p_from
  RETURNING id INTO v_new;
  FOR g IN SELECT * FROM content.ingredient_group WHERE version_id = p_from ORDER BY position LOOP
    INSERT INTO content.ingredient_group(version_id, position, name) VALUES (v_new, g.position, g.name)
      RETURNING id INTO v_group;
    INSERT INTO content.recipe_ingredient(version_id, group_id, position, ingredient_id, form_id, prep_state_id,
           prep_detail, quantity_min, quantity_max, unit_code, qualitative_amount, is_optional, alternative_set, line_role, note)
    SELECT v_new, v_group, position, ingredient_id, form_id, prep_state_id, prep_detail, quantity_min, quantity_max,
           unit_code, qualitative_amount, is_optional, alternative_set, line_role, note
      FROM content.recipe_ingredient WHERE group_id = g.id;
  END LOOP;
  FOR s IN SELECT * FROM content.recipe_step WHERE version_id = p_from ORDER BY position LOOP
    INSERT INTO content.recipe_step(version_id, position, instruction, timer_seconds, timer_label, target_temp_c)
    VALUES (v_new, s.position, s.instruction, s.timer_seconds, s.timer_label, s.target_temp_c) RETURNING id INTO v_step;
    INSERT INTO content.recipe_step_technique SELECT v_step, technique_id FROM content.recipe_step_technique WHERE step_id = s.id;
  END LOOP;
  INSERT INTO content.recipe_version_equipment SELECT v_new, equipment_id, note FROM content.recipe_version_equipment WHERE version_id = p_from;
  INSERT INTO content.recipe_version_claim SELECT v_new, claim_id, reliance FROM content.recipe_version_claim WHERE version_id = p_from;
  RETURN v_new;
END $$;

-- ======================================================================
-- 8. Verification: controlled recording, order, evidence gate, revocation
-- ======================================================================
CREATE FUNCTION content.guard_verification() RETURNS trigger LANGUAGE plpgsql AS $$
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
      SELECT string_agg(e.claim_key || ' (' || rc.reliance || ')', ', ' ORDER BY e.claim_key) INTO bad
        FROM content.recipe_version_claim rc JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
       WHERE rc.version_id = NEW.version_id
         AND NOT CASE rc.reliance WHEN 'characteristic' THEN e.usable_as_characteristic
                                  ELSE e.usable_as_optional_feature END;
      IF bad IS NOT NULL THEN
        RAISE EXCEPTION 'Source verified refused: claims do not meet the evidence rules: %', bad;
      END IF;
    END IF;
  ELSIF NEW.outcome = 'revoked' AND st.status_rank < content.status_rank(NEW.step) THEN
    RAISE EXCEPTION 'cannot revoke %: it does not currently count (status %)', NEW.step, st.status;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER verification_order BEFORE INSERT ON content.verification_event
  FOR EACH ROW EXECUTE FUNCTION content.guard_verification();

CREATE FUNCTION content.append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION '% is append-only; record a new event instead', TG_TABLE_NAME; END $$;
CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON content.verification_event
  FOR EACH ROW EXECUTE FUNCTION content.append_only();
CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON audit.publication_event
  FOR EACH ROW EXECUTE FUNCTION content.append_only();
CREATE TRIGGER append_only BEFORE UPDATE OR DELETE ON audit.change_log
  FOR EACH ROW EXECUTE FUNCTION content.append_only();

CREATE FUNCTION content.record_verification(p_version bigint, p_step text, p_outcome text, p_editor bigint,
       p_note text, p_checklist jsonb DEFAULT NULL, p_kitchen_log jsonb DEFAULT NULL,
       p_self_review boolean DEFAULT false) RETURNS bigint
LANGUAGE plpgsql AS $$
DECLARE v_id bigint; v_recipe bigint; v_rank int; v_variant bigint;
BEGIN
  INSERT INTO content.verification_event(version_id, step, outcome, performed_by, note, checklist, kitchen_log, is_self_review)
  VALUES (p_version, p_step, p_outcome, p_editor, p_note, p_checklist, p_kitchen_log, p_self_review)
  RETURNING id INTO v_id;
  -- a live version that drops below Editorial reviewed is withdrawn at once, and so is a variant
  -- left with no live recipe
  SELECT s.recipe_id, s.status_rank INTO v_recipe, v_rank FROM content.version_state s WHERE s.version_id = p_version;
  IF v_rank < 2 AND EXISTS (SELECT 1 FROM content.recipe_publication WHERE recipe_id = v_recipe AND version_id = p_version) THEN
    DELETE FROM content.recipe_publication WHERE recipe_id = v_recipe;
    INSERT INTO audit.publication_event(entity, entity_id, action, previous_version_id, reason, performed_by)
    VALUES ('recipe', v_recipe, 'auto_withdraw', p_version, 'verification ' || p_outcome || ': ' || p_step, p_editor);
    SELECT variant_id INTO v_variant FROM content.recipe WHERE id = v_recipe;
    IF v_variant IS NOT NULL AND NOT content.variant_has_live_recipe(v_variant)
       AND EXISTS (SELECT 1 FROM content.variant WHERE id = v_variant AND publication_state = 'published') THEN
      UPDATE content.variant SET publication_state = 'withdrawn' WHERE id = v_variant;
      INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
      VALUES ('variant', v_variant, 'auto_withdraw', 'no live Editorial reviewed recipe remains', p_editor);
    END IF;
  END IF;
  PERFORM content.refresh_search();
  RETURN v_id;
END $$;

-- ======================================================================
-- 9. Publication
-- ======================================================================
CREATE FUNCTION content.variant_has_live_recipe(p_variant bigint) RETURNS boolean
LANGUAGE sql STABLE AS $$
  SELECT EXISTS (SELECT 1 FROM content.recipe r
                   JOIN content.recipe_publication p ON p.recipe_id = r.id
                   JOIN content.version_state s ON s.version_id = p.version_id
                  WHERE r.variant_id = p_variant AND s.status_rank >= 2)
$$;

CREATE FUNCTION content.guard_recipe_publication() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE r record; bad text;
BEGIN
  IF NOT content.in_controlled_operation() THEN
    RAISE EXCEPTION 'publish only through content.publish_recipe_version';
  END IF;
  PERFORM 1 FROM content.recipe_version WHERE id = NEW.version_id FOR SHARE;
  SELECT s.locked_at, s.status, s.status_rank, d.publication_state AS dish_state,
         rc.variant_id, va.publication_state AS variant_state, va.identity_status AS variant_identity
    INTO r
    FROM content.version_state s
    JOIN content.recipe rc ON rc.id = s.recipe_id
    JOIN content.dish d ON d.id = rc.dish_id
    LEFT JOIN content.variant va ON va.id = rc.variant_id
   WHERE s.version_id = NEW.version_id;
  IF r.locked_at IS NULL THEN RAISE EXCEPTION 'cannot publish an unlocked draft'; END IF;
  IF r.status_rank < 2 THEN RAISE EXCEPTION 'only Editorial reviewed or higher can go live (status %)', r.status; END IF;
  IF r.dish_state <> 'published' THEN RAISE EXCEPTION 'the dish is not published'; END IF;
  IF r.variant_id IS NOT NULL AND (r.variant_state <> 'published' OR r.variant_identity <> 'approved') THEN
    RAISE EXCEPTION 'the variant is provisional or unpublished';
  END IF;
  SELECT string_agg(e.claim_key, ', ') INTO bad
    FROM content.recipe_version_claim rc JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
   WHERE rc.version_id = NEW.version_id AND NOT e.public_ok;
  IF bad IS NOT NULL THEN RAISE EXCEPTION 'claims this recipe relies on are not approved for publication: %', bad; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER publication_gate BEFORE INSERT OR UPDATE ON content.recipe_publication
  FOR EACH ROW EXECUTE FUNCTION content.guard_recipe_publication();

-- a published variant must always have at least one live Editorial reviewed recipe (checked at commit)
CREATE FUNCTION content.check_variant_live_recipe() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_id bigint;
BEGIN
  IF TG_TABLE_NAME = 'variant' THEN v_id := NEW.id;
  ELSIF TG_OP = 'DELETE' THEN SELECT variant_id INTO v_id FROM content.recipe WHERE id = OLD.recipe_id;
  ELSE SELECT variant_id INTO v_id FROM content.recipe WHERE id = NEW.recipe_id;
  END IF;
  IF v_id IS NOT NULL
     AND EXISTS (SELECT 1 FROM content.variant WHERE id = v_id AND publication_state = 'published')
     AND NOT content.variant_has_live_recipe(v_id) THEN
    RAISE EXCEPTION 'published variant % has no live Editorial reviewed recipe', v_id;
  END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER variant_live_recipe AFTER INSERT OR UPDATE OF publication_state ON content.variant
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION content.check_variant_live_recipe();
CREATE CONSTRAINT TRIGGER variant_live_recipe AFTER INSERT OR UPDATE OR DELETE ON content.recipe_publication
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION content.check_variant_live_recipe();

-- Publishes a recipe version. With p_publish_parents the dish and variant are published in the same
-- transaction, so a first release has no circular prerequisite (2.6B).
CREATE FUNCTION content.publish_recipe_version(p_version bigint, p_editor bigint, p_reason text,
                                               p_publish_parents boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_recipe bigint; v_dish bigint; v_variant bigint; v_prev bigint;
BEGIN
  SELECT r.id, r.dish_id, r.variant_id INTO v_recipe, v_dish, v_variant
    FROM content.recipe_version v JOIN content.recipe r ON r.id = v.recipe_id WHERE v.id = p_version;
  IF v_recipe IS NULL THEN RAISE EXCEPTION 'version % does not exist', p_version; END IF;
  PERFORM 1 FROM content.recipe WHERE id = v_recipe FOR UPDATE;     -- serialise publications of this recipe
  SET CONSTRAINTS content.variant_live_recipe DEFERRED;              -- variant and its first recipe go live together
  IF p_publish_parents THEN
    IF EXISTS (SELECT 1 FROM content.dish WHERE id = v_dish AND publication_state <> 'published') THEN
      UPDATE content.dish SET publication_state = 'published', published_at = now() WHERE id = v_dish;
      INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
      VALUES ('dish', v_dish, 'publish', p_reason, p_editor);
    END IF;
    IF v_variant IS NOT NULL
       AND EXISTS (SELECT 1 FROM content.variant WHERE id = v_variant AND publication_state <> 'published') THEN
      UPDATE content.variant SET publication_state = 'published', published_at = now() WHERE id = v_variant;
      INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
      VALUES ('variant', v_variant, 'publish', p_reason, p_editor);
    END IF;
  END IF;
  SELECT version_id INTO v_prev FROM content.recipe_publication WHERE recipe_id = v_recipe;
  INSERT INTO content.recipe_publication(recipe_id, version_id, published_by)
  VALUES (v_recipe, p_version, p_editor)
  ON CONFLICT (recipe_id) DO UPDATE SET version_id = EXCLUDED.version_id,
        published_at = now(), published_by = EXCLUDED.published_by;
  INSERT INTO audit.publication_event(entity, entity_id, action, version_id, previous_version_id, reason, performed_by)
  VALUES ('recipe', v_recipe, CASE WHEN v_prev IS NULL THEN 'publish' ELSE 'replace' END, p_version, v_prev, p_reason, p_editor);
  PERFORM content.refresh_search();
END $$;

CREATE FUNCTION content.withdraw_recipe(p_recipe bigint, p_editor bigint, p_reason text,
                                        p_withdraw_variant boolean DEFAULT false) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE v_prev bigint; v_variant bigint;
BEGIN
  PERFORM 1 FROM content.recipe WHERE id = p_recipe FOR UPDATE;
  DELETE FROM content.recipe_publication WHERE recipe_id = p_recipe RETURNING version_id INTO v_prev;
  IF v_prev IS NULL THEN RAISE EXCEPTION 'recipe % is not published', p_recipe; END IF;
  INSERT INTO audit.publication_event(entity, entity_id, action, previous_version_id, reason, performed_by)
  VALUES ('recipe', p_recipe, 'withdraw', v_prev, p_reason, p_editor);
  SELECT variant_id INTO v_variant FROM content.recipe WHERE id = p_recipe;
  IF v_variant IS NOT NULL AND NOT content.variant_has_live_recipe(v_variant)
     AND EXISTS (SELECT 1 FROM content.variant WHERE id = v_variant AND publication_state = 'published') THEN
    IF NOT p_withdraw_variant THEN
      RAISE EXCEPTION 'this is the last live recipe of variant %; withdraw the variant too (p_withdraw_variant => true)', v_variant;
    END IF;
    UPDATE content.variant SET publication_state = 'withdrawn' WHERE id = v_variant;
    INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
    VALUES ('variant', v_variant, 'withdraw', p_reason, p_editor);
  END IF;
  PERFORM content.refresh_search();
END $$;

-- withdrawing a dish withdraws its variants and live recipes in one transaction
CREATE FUNCTION content.withdraw_dish(p_dish bigint, p_editor bigint, p_reason text) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE r record;
BEGIN
  FOR r IN SELECT p.recipe_id, p.version_id FROM content.recipe_publication p JOIN content.recipe rc ON rc.id = p.recipe_id
            WHERE rc.dish_id = p_dish FOR UPDATE OF p LOOP
    DELETE FROM content.recipe_publication WHERE recipe_id = r.recipe_id;
    INSERT INTO audit.publication_event(entity, entity_id, action, previous_version_id, reason, performed_by)
    VALUES ('recipe', r.recipe_id, 'withdraw', r.version_id, p_reason, p_editor);
  END LOOP;
  UPDATE content.variant SET publication_state = 'withdrawn' WHERE dish_id = p_dish AND publication_state = 'published';
  UPDATE content.dish SET publication_state = 'withdrawn' WHERE id = p_dish;
  INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
  VALUES ('dish', p_dish, 'withdraw', p_reason, p_editor);
  PERFORM content.refresh_search();
END $$;

-- approvals for claims, characteristics and media
CREATE FUNCTION content.approve_claim_for_publication(p_claim bigint, p_editor bigint, p_note text DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE c record; probs text;
BEGIN
  SELECT * INTO c FROM content.claim WHERE id = p_claim FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'claim % does not exist', p_claim; END IF;
  SELECT string_agg(code, ', ') INTO probs FROM content.claim_problem WHERE claim_id = p_claim;
  IF probs IS NOT NULL THEN RAISE EXCEPTION 'claim % cannot be approved: %', c.claim_key, probs; END IF;
  IF c.evidence_status IN ('disputed','unsupported') AND length(btrim(coalesce(p_note,''))) < 10 THEN
    RAISE EXCEPTION 'a % claim needs a review note explaining how it is labelled', c.evidence_status;
  END IF;
  IF c.evidence_status = 'unsupported' AND c.kind NOT IN ('origin','historical','naming') THEN
    RAISE EXCEPTION 'an unsupported claim can only be shown as a labelled legend (origin, historical or naming)';
  END IF;
  UPDATE content.claim SET public_state = 'approved', public_reviewed_by = p_editor,
         public_reviewed_at = now(), public_review_note = p_note WHERE id = p_claim;
  INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
  VALUES ('claim', p_claim, 'approve', coalesce(p_note, 'approved'), p_editor);
  PERFORM content.refresh_search();
END $$;

CREATE FUNCTION content.approve_characteristic_for_publication(p_char bigint, p_editor bigint) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE vc record; e record;
BEGIN
  SELECT * INTO vc FROM content.variant_characteristic WHERE id = p_char FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'characteristic % does not exist', p_char; END IF;
  SELECT * INTO e FROM content.claim_eligibility WHERE claim_id = vc.claim_id;
  IF NOT e.public_ok THEN RAISE EXCEPTION 'its claim % is not approved for publication', e.claim_key; END IF;
  IF e.evidence_status = 'unsupported' THEN RAISE EXCEPTION 'an unsupported claim cannot describe a characteristic'; END IF;
  IF (e.evidence_status = 'disputed') <> (vc.typicality = 'disputed') THEN
    RAISE EXCEPTION 'typicality must be "disputed" exactly when its claim is disputed';
  END IF;
  UPDATE content.variant_characteristic SET public_state = 'approved', public_reviewed_by = p_editor,
         public_reviewed_at = now() WHERE id = p_char;
  INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
  VALUES ('characteristic', p_char, 'approve', 'approved', p_editor);
  PERFORM content.refresh_search();
END $$;

CREATE FUNCTION content.approve_media_for_publication(p_media bigint, p_editor bigint) RETURNS void
LANGUAGE plpgsql AS $$
DECLARE m record; probs text;
BEGIN
  SELECT * INTO m FROM content.media_asset WHERE id = p_media FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'media % does not exist', p_media; END IF;
  SELECT string_agg(code, ', ') INTO probs FROM content.media_problem WHERE media_id = p_media;
  IF probs IS NOT NULL THEN RAISE EXCEPTION 'media % cannot be approved: %', p_media, probs; END IF;
  UPDATE content.media_asset SET public_state = 'approved', public_reviewed_by = p_editor,
         public_reviewed_at = now() WHERE id = p_media;
  INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
  VALUES ('media', p_media, 'approve', 'approved', p_editor);
END $$;

CREATE FUNCTION content.unapprove(p_entity text, p_id bigint, p_editor bigint, p_reason text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  CASE p_entity
    WHEN 'claim' THEN UPDATE content.claim SET public_state = 'not_public', public_reviewed_by = NULL, public_reviewed_at = NULL WHERE id = p_id;
    WHEN 'characteristic' THEN UPDATE content.variant_characteristic SET public_state = 'not_public', public_reviewed_by = NULL, public_reviewed_at = NULL WHERE id = p_id;
    WHEN 'media' THEN UPDATE content.media_asset SET public_state = 'not_public', public_reviewed_by = NULL, public_reviewed_at = NULL WHERE id = p_id;
    ELSE RAISE EXCEPTION 'unknown entity %', p_entity;
  END CASE;
  IF NOT FOUND THEN RAISE EXCEPTION '% % does not exist', p_entity, p_id; END IF;
  INSERT INTO audit.publication_event(entity, entity_id, action, reason, performed_by)
  VALUES (p_entity, p_id, 'unapprove', p_reason, p_editor);
  PERFORM content.refresh_search();
END $$;

-- media rules (2.6B): checked at approval and again live in pub.media
CREATE VIEW content.media_problem AS
SELECT m.id AS media_id, x.code
  FROM content.media_asset m
  JOIN content.licence l ON l.code = m.licence_code
  CROSS JOIN LATERAL (VALUES
    ('rights_not_cleared',        m.rights_check <> 'cleared'),
    ('not_uploaded',              m.storage_key IS NULL),
    ('licence_not_commercial',    NOT l.allows_commercial),
    ('no_attribution',            l.requires_attribution AND length(btrim(m.attribution_text)) = 0),
    ('share_alike_edit_unnoted',  l.share_alike AND m.is_edited AND m.edit_note IS NULL),
    ('derivatives_not_allowed',   m.is_edited AND NOT l.allows_derivatives),
    ('blocking_flag',             m.flags && ARRAY['branding','identifiable_person','authorship_doubt']::text[])
  ) AS x(code, failed)
 WHERE x.failed;

-- ======================================================================
-- 10. Graph cycles: place containment and ingredient composition
-- ======================================================================
CREATE FUNCTION content.guard_place_cycle() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.link_type <> 'contained_in' THEN RETURN NEW; END IF;
  PERFORM pg_advisory_xact_lock(hashtext('place_link_contained_in'));
  IF EXISTS (
    WITH RECURSIVE up(id) AS (
      SELECT NEW.to_place_id
      UNION
      SELECT pl.to_place_id FROM content.place_link pl JOIN up ON pl.from_place_id = up.id
       WHERE pl.link_type = 'contained_in' AND pl.id IS DISTINCT FROM NEW.id
    )
    SELECT 1 FROM up WHERE id = NEW.from_place_id)
  THEN
    RAISE EXCEPTION 'place link would create a containment cycle';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER place_cycle BEFORE INSERT OR UPDATE ON content.place_link
  FOR EACH ROW EXECUTE FUNCTION content.guard_place_cycle();

CREATE FUNCTION content.guard_component_cycle() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('ingredient_component'));
  IF EXISTS (
    WITH RECURSIVE down(id) AS (
      SELECT NEW.component_id
      UNION
      SELECT c.component_id FROM content.ingredient_component c JOIN down ON c.composite_id = down.id
    )
    SELECT 1 FROM down WHERE id = NEW.composite_id)
  THEN
    RAISE EXCEPTION 'ingredient component would create a composition cycle';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER component_cycle BEFORE INSERT OR UPDATE ON content.ingredient_component
  FOR EACH ROW EXECUTE FUNCTION content.guard_component_cycle();

-- ======================================================================
-- 11. Shared alias text must be marked ambiguous on every ingredient that uses it
-- ======================================================================
CREATE FUNCTION content.check_alias_ambiguity() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM content.ingredient_alias a
     WHERE a.alias_key = NEW.alias_key AND a.language = NEW.language
     GROUP BY a.alias_key
    HAVING count(DISTINCT a.ingredient_id) > 1 AND bool_or(NOT a.is_ambiguous))
  THEN
    RAISE EXCEPTION 'alias "%" (%) is used by several ingredients; mark every use as ambiguous', NEW.alias, NEW.language;
  END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER alias_ambiguity AFTER INSERT OR UPDATE ON content.ingredient_alias
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION content.check_alias_ambiguity();

-- ======================================================================
-- 12. Generic audit trail
-- ======================================================================
CREATE FUNCTION audit.log_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO audit.change_log(table_name, row_id, action, changed_by, old_row, new_row)
  VALUES (TG_TABLE_NAME,
          CASE WHEN TG_OP='DELETE' THEN (to_jsonb(OLD)->>'id')::bigint ELSE (to_jsonb(NEW)->>'id')::bigint END,
          TG_OP, session_user,
          CASE WHEN TG_OP IN ('UPDATE','DELETE') THEN to_jsonb(OLD) END,
          CASE WHEN TG_OP IN ('INSERT','UPDATE') THEN to_jsonb(NEW) END);
  RETURN NULL;
END $$;
DO $$ DECLARE t text; BEGIN
  FOREACH t IN ARRAY ARRAY['dish_family','dish','dish_classification','variant','variant_criterion','culinary_name',
    'claim','claim_evidence','claim_evidence_exception','source','culinary_relationship','culinary_association',
    'place','place_link','ingredient','ingredient_alias','ingredient_allergen','ingredient_component',
    'ingredient_unit_conversion','variant_characteristic','recipe','recipe_version','media_asset','media_link',
    'cultural_review'] LOOP
    EXECUTE format('CREATE TRIGGER audit AFTER INSERT OR UPDATE OR DELETE ON content.%I
                    FOR EACH ROW EXECUTE FUNCTION audit.log_change()', t);
  END LOOP;
END $$;
