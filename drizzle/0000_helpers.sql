-- Helper functions used by table checks and generated columns. Must exist before the tables.
-- Owned by this custom migration (see docs/architecture/database/MIGRATIONS.md).
CREATE SCHEMA IF NOT EXISTS content;
CREATE SCHEMA IF NOT EXISTS audit;

CREATE FUNCTION content.slug_ok(s text) RETURNS boolean
  LANGUAGE sql IMMUTABLE PARALLEL SAFE SET search_path = pg_catalog
  AS $$ SELECT s ~ '^[a-z0-9]+(-[a-z0-9]+)*$' AND length(s) <= 80 $$;

CREATE FUNCTION content.search_key(t text) RETURNS text
  LANGUAGE sql IMMUTABLE PARALLEL SAFE SET search_path = pg_catalog
  AS $$ SELECT btrim(regexp_replace(
           regexp_replace(lower(ext.unaccent('ext.unaccent'::regdictionary, normalize(t, NFC))),
                          '[\u200c\u200d]', '', 'g'),
           '\s+', ' ', 'g')) $$;

CREATE FUNCTION content.checklist_complete(c jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path = pg_catalog AS $$
  -- coalesce: a CHECK constraint accepts NULL, so a missing key must give false, not NULL
  SELECT coalesce(c IS NOT NULL AND jsonb_typeof(c) = 'object'
     AND (SELECT bool_and(jsonb_typeof(c -> k) = 'boolean' AND (c ->> k)::boolean)
            FROM unnest(ARRAY['quantities_checked','times_checked','scaling_checked','food_safety_checked',
                              'allergens_checked','claims_match_sources','originality_checked']) k)
     AND jsonb_typeof(c -> 'reviewer_notes') = 'string' AND length(btrim(c ->> 'reviewer_notes')) >= 10, false)
$$;

CREATE FUNCTION content.kitchen_log_complete(k jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path = pg_catalog AS $$
  SELECT coalesce(k IS NOT NULL AND jsonb_typeof(k) = 'object'
     AND coalesce(k ->> 'cooked_on','') ~ '^\d{4}-\d{2}-\d{2}$'
     AND length(btrim(coalesce(k ->> 'cooked_by',''))) >= 2
     AND coalesce(k ->> 'servings_made','') ~ '^[1-9][0-9]*$'
     AND coalesce(k ->> 'observed_total_min','') ~ '^[1-9][0-9]*$'
     AND jsonb_typeof(k -> 'deviations') = 'string' AND length(btrim(k ->> 'deviations')) >= 4
     AND jsonb_typeof(k -> 'result_notes') = 'string' AND length(btrim(k ->> 'result_notes')) >= 10, false)
$$;
