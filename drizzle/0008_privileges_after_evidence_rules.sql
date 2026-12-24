-- Re-applies the standing privilege rules (MIGRATIONS.md: privileges run again after new objects),
-- with three Phase 2.7 changes: editors cannot write content.deployment_environment; the two
-- automatic-change trigger functions run as the owner; editors cannot call the internal helpers.
-- Dishverse Phase 2.6B design: ownership, privileges and SECURITY DEFINER review.
-- Runs as dv_owner, at the end of every migration that adds objects.
SET LOCAL search_path = content, ext, pg_catalog;

-- ---------- schemas ----------
REVOKE ALL ON SCHEMA content, pub, audit FROM PUBLIC;
GRANT USAGE ON SCHEMA content TO dv_editor;
GRANT USAGE ON SCHEMA audit   TO dv_editor;
GRANT USAGE ON SCHEMA pub     TO dv_editor, dv_web_reader;

-- ---------- functions: nothing runs for PUBLIC ----------
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA content, pub, audit FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE dv_owner REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- every function gets a fixed search path with no writable schema; pg_temp last
DO $$ DECLARE f regprocedure; BEGIN
  FOR f IN SELECT p.oid::regprocedure FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname IN ('content','pub','audit')
              AND p.proname NOT IN ('slug_ok','search_key','checklist_complete','kitchen_log_complete') LOOP
    EXECUTE format('ALTER FUNCTION %s SET search_path = pg_catalog, ext, pg_temp', f);
  END LOOP;
END $$;

-- controlled operations and public functions run as the owner
DO $$ DECLARE f text; BEGIN
  FOREACH f IN ARRAY ARRAY[
    'content.lock_version(bigint,bigint)',
    'content.correct_version_text(bigint,text,text,text,bigint)',
    'content.correct_ingredient_note(bigint,text,text,bigint)',
    'content.record_verification(bigint,text,text,bigint,text,jsonb,jsonb,boolean)',
    'content.publish_recipe_version(bigint,bigint,text,boolean)',
    'content.withdraw_recipe(bigint,bigint,text,boolean)',
    'content.withdraw_dish(bigint,bigint,text)',
    'content.approve_claim_for_publication(bigint,bigint,text)',
    'content.approve_characteristic_for_publication(bigint,bigint)',
    'content.approve_media_for_publication(bigint,bigint)',
    'content.unapprove(text,bigint,bigint,text)',
    'content.refresh_search()',
    'audit.log_change()',
    'content.on_evidence_change()',
    'content.on_cultural_review_change()',
    'pub.search(text,integer)',
    'pub.compare_characteristics(text,text[])',
    'pub.compare_recipe_ingredients(text[])',
    'pub.dishes_for_place(text)'] LOOP
    EXECUTE format('ALTER FUNCTION %s SECURITY DEFINER', f);
  END LOOP;
END $$;

-- ---------- editor: read everything editorial, write through narrow paths ----------
GRANT SELECT ON ALL TABLES IN SCHEMA content TO dv_editor;
GRANT SELECT ON ALL TABLES IN SCHEMA audit   TO dv_editor;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA content TO dv_editor;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA pub     TO dv_editor;
GRANT SELECT ON ALL TABLES IN SCHEMA pub TO dv_editor;

-- Writable tables: all content tables except the two written only by controlled operations.
-- Publication and lock columns are excluded column by column (triggers enforce the same rule).
DO $$
DECLARE t text; cols text; protected text[];
BEGIN
  FOR t IN SELECT c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'content' AND c.relkind = 'r'
              AND c.relname NOT IN ('verification_event','recipe_publication','deployment_environment') LOOP
    protected := CASE t
      WHEN 'recipe_version' THEN ARRAY['locked_at','locked_by']
      WHEN 'dish'    THEN ARRAY['publication_state','published_at']
      WHEN 'variant' THEN ARRAY['publication_state','published_at']
      WHEN 'claim'   THEN ARRAY['public_state','public_reviewed_by','public_reviewed_at','public_review_note']
      WHEN 'variant_characteristic' THEN ARRAY['public_state','public_reviewed_by','public_reviewed_at']
      WHEN 'media_asset' THEN ARRAY['public_state','public_reviewed_by','public_reviewed_at']
      ELSE ARRAY[]::text[] END;
    SELECT string_agg(quote_ident(a.attname), ', ' ORDER BY a.attnum) INTO cols
      FROM pg_attribute a
     WHERE a.attrelid = ('content.' || quote_ident(t))::regclass AND a.attnum > 0 AND NOT a.attisdropped
       AND a.attidentity = '' AND a.attgenerated = '' AND a.attname <> ALL (protected);
    EXECUTE format('GRANT INSERT (%s), UPDATE (%s) ON content.%I TO dv_editor', cols, cols, t);
    EXECUTE format('GRANT DELETE ON content.%I TO dv_editor', t);
  END LOOP;
END $$;

-- ---------- web reader: public views and public functions only ----------
GRANT SELECT ON ALL TABLES IN SCHEMA pub TO dv_web_reader;
REVOKE SELECT ON pub.search_entry FROM dv_web_reader;     -- reached only through pub.search (live-filtered)
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA pub TO dv_web_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE dv_owner IN SCHEMA pub GRANT SELECT ON TABLES TO dv_web_reader, dv_editor;
ALTER DEFAULT PRIVILEGES FOR ROLE dv_owner IN SCHEMA pub GRANT EXECUTE ON FUNCTIONS TO dv_web_reader, dv_editor;
ALTER DEFAULT PRIVILEGES FOR ROLE dv_owner IN SCHEMA content GRANT SELECT ON TABLES TO dv_editor;
ALTER DEFAULT PRIVILEGES FOR ROLE dv_owner IN SCHEMA content GRANT EXECUTE ON FUNCTIONS TO dv_editor;
-- Write grants on new content tables are not defaulted: each migration re-runs the block above,
-- so a new table is never writable by accident.

-- internal helpers: reached only through the security-definer triggers above
REVOKE EXECUTE ON FUNCTION content.invalidate_claims(bigint[], text) FROM dv_editor;
REVOKE EXECUTE ON FUNCTION content.auto_withdraw_recipe(bigint, text) FROM dv_editor;
