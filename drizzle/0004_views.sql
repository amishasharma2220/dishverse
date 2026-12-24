-- Dishverse Phase 2.6B design: derived views, public surface, search, comparison, geography.
-- Runs as dv_owner. Public views call no content functions (callers would need EXECUTE on them);
-- they read content tables through the view owner's privileges.
CREATE SCHEMA IF NOT EXISTS pub;
SET LOCAL search_path = content, ext, pg_catalog;

-- ======================================================================
-- 1. Ingredient expansion: recipe lines down to declared components
-- ======================================================================
-- Composition cycles are refused by a trigger; the depth cap is a second guard and anything it cuts
-- off is marked incomplete, never "free from" (2.6B).
CREATE VIEW content.version_expanded AS
WITH RECURSIVE x AS (
  SELECT ri.version_id, ri.id AS line_id, ri.ingredient_id, ri.form_id, ri.is_optional, ri.alternative_set,
         ri.line_role, 0 AS depth, ARRAY[ri.ingredient_id] AS path
    FROM content.recipe_ingredient ri
  UNION ALL
  SELECT x.version_id, x.line_id, c.component_id, NULL::bigint, x.is_optional, x.alternative_set,
         x.line_role, x.depth + 1, x.path || c.component_id
    FROM x
    JOIN content.ingredient i ON i.id = x.ingredient_id AND i.composition_declared
    JOIN content.ingredient_component c ON c.composite_id = x.ingredient_id
   WHERE x.depth < 8 AND c.component_id <> ALL (x.path)
)
SELECT x.version_id, x.line_id, x.ingredient_id, x.form_id, x.is_optional, x.alternative_set, x.line_role, x.depth,
       i.animal_origin,
       (   i.allergen_profile = 'incomplete'
        OR (i.kind <> 'single' AND NOT i.composition_declared)
        OR (i.kind <> 'single' AND i.composition_declared
            AND (x.depth >= 8 OR NOT EXISTS (SELECT 1 FROM content.ingredient_component c WHERE c.composite_id = i.id)))
       ) AS allergen_incomplete,
       (   i.animal_origin = 'unknown'
        OR (i.kind <> 'single' AND i.composition_declared AND x.depth >= 8)
       ) AS origin_unknown
  FROM x JOIN content.ingredient i ON i.id = x.ingredient_id;

-- A "unit" is one decision a cook makes: a single line, or one alternative set (pick one line).
CREATE VIEW content.version_allergen AS
WITH line AS (
  SELECT e.version_id, e.line_id, e.is_optional, e.alternative_set, e.line_role, a.code AS allergen_code,
         coalesce(bool_or(ia.status = 'contains'), false)    AS c,
         coalesce(bool_or(ia.status = 'may_contain'), false) AS m,
         bool_or(e.allergen_incomplete) AS u
    FROM content.version_expanded e
   CROSS JOIN content.allergen a
    LEFT JOIN content.ingredient_allergen ia
           ON ia.ingredient_id = e.ingredient_id AND ia.allergen_code = a.code
          AND (ia.form_id IS NULL OR ia.form_id = e.form_id)
   GROUP BY 1,2,3,4,5,6
),
unit AS (
  SELECT version_id, allergen_code,
         bool_and(c) AS all_c, bool_or(c) AS any_c, bool_or(m) AS any_m, bool_or(u AND NOT c) AS any_u,
         bool_and(is_optional) AS opt, bool_and(line_role = 'not_eaten_contact') AS contact
    FROM line
   GROUP BY version_id, allergen_code, coalesce('a' || alternative_set, 'l' || line_id)
),
f AS (
  SELECT version_id, allergen_code,
    bool_or(all_c AND NOT opt AND NOT contact)                 AS firm,
    bool_or(any_u AND NOT opt)                                 AS req_unknown,
    bool_or(any_c AND NOT all_c AND NOT opt AND NOT contact)   AS choice,
    bool_or(NOT opt AND (any_m OR (contact AND any_c)))        AS may,
    bool_or(opt AND any_c)                                     AS if_opt,
    bool_or(opt AND (any_m OR any_u))                          AS opt_uncertain
  FROM unit GROUP BY version_id, allergen_code
)
SELECT version_id, allergen_code,
  CASE WHEN firm          THEN 'contains'
       WHEN req_unknown   THEN 'unknown'
       WHEN choice        THEN 'depends_on_choice'
       WHEN may           THEN 'may_contain'
       WHEN if_opt        THEN 'contains_if_optional_used'
       WHEN opt_uncertain THEN 'uncertain_if_optional_used'
       ELSE 'does_not_contain' END AS status
  FROM f;

-- Diets (decision 4): vegetarian excludes meat, fish and egg; egg is disclosed separately.
-- Contact-only lines (a dough seal) count as eaten here: the conservative reading.
CREATE VIEW content.version_diet AS
WITH line AS (
  SELECT version_id, line_id, is_optional, alternative_set,
         bool_or(animal_origin IN ('meat','fish_seafood'))                  AS meat,
         bool_or(animal_origin = 'egg')                                     AS egg,
         bool_or(animal_origin IN ('meat','fish_seafood','egg','dairy','honey')) AS animal,
         bool_or(origin_unknown)                                            AS unk
    FROM content.version_expanded GROUP BY 1,2,3,4
),
unit AS (
  SELECT version_id, bool_and(is_optional) AS opt,
         bool_and(meat) AS all_meat, bool_or(meat) AS any_meat,
         bool_and(egg) AS all_egg, bool_or(egg) AS any_egg,
         bool_and(animal) AS all_animal, bool_or(animal) AS any_animal,
         bool_or(unk) AS any_unk, count(*) > 1 AS is_choice
    FROM line GROUP BY version_id, coalesce('a' || alternative_set, 'l' || line_id)
),
f AS (
  SELECT version_id,
    bool_or(NOT opt AND all_meat) AS r_meat, bool_or(NOT opt AND all_egg) AS r_egg,
    bool_or(NOT opt AND all_animal) AS r_animal, bool_or(NOT opt AND any_unk) AS r_unk,
    bool_or(NOT opt AND is_choice AND (any_meat OR any_egg) AND NOT all_meat) AS choice_veg,
    bool_or(NOT opt AND is_choice AND any_egg AND NOT all_egg) AS choice_egg,
    bool_or(NOT opt AND is_choice AND any_animal AND NOT all_animal) AS choice_vegan,
    bool_or(opt AND (any_meat OR any_egg)) AS o_veg, bool_or(opt AND any_egg) AS o_egg,
    bool_or(opt AND any_animal) AS o_animal, bool_or(opt AND any_unk) AS o_unk
  FROM unit GROUP BY version_id
)
SELECT version_id,
  CASE WHEN r_meat THEN 'not_vegetarian' WHEN r_egg THEN 'contains_egg' WHEN r_unk THEN 'unknown'
       WHEN choice_veg THEN 'depends_on_choice' WHEN o_veg OR o_unk THEN 'vegetarian_if_optional_omitted'
       ELSE 'vegetarian' END AS vegetarian,
  CASE WHEN r_egg THEN 'contains' WHEN r_unk THEN 'unknown' WHEN choice_egg THEN 'depends_on_choice'
       WHEN o_egg THEN 'optional' WHEN o_unk THEN 'unknown_if_optional_used' ELSE 'none' END AS egg,
  CASE WHEN r_animal THEN 'not_vegan' WHEN r_unk THEN 'unknown' WHEN choice_vegan THEN 'depends_on_choice'
       WHEN o_animal OR o_unk THEN 'vegan_if_optional_omitted' ELSE 'vegan' END AS vegan
  FROM f;

-- grams for a line, only from mass units or a recorded ingredient-specific conversion (2.6B)
CREATE VIEW content.recipe_ingredient_grams AS
SELECT ri.id AS line_id, ri.version_id,
       CASE WHEN u.dimension = 'mass' THEN ri.quantity_min * u.to_base
            ELSE ri.quantity_min * cv.grams_per_unit END AS grams_min,
       CASE WHEN u.dimension = 'mass' THEN ri.quantity_max * u.to_base
            ELSE ri.quantity_max * cv.grams_per_unit END AS grams_max,
       (u.dimension <> 'mass' AND cv.is_estimate) AS is_estimate
  FROM content.recipe_ingredient ri
  JOIN content.unit u ON u.code = ri.unit_code
  LEFT JOIN LATERAL (
    SELECT c.grams_per_unit, c.is_estimate FROM content.ingredient_unit_conversion c
     WHERE c.ingredient_id = ri.ingredient_id AND c.unit_code = ri.unit_code
       AND (c.form_id = ri.form_id OR c.form_id IS NULL)
     ORDER BY c.form_id NULLS LAST LIMIT 1) cv ON true;

-- ======================================================================
-- 2. What is live (single definitions reused by every public view)
-- ======================================================================
CREATE VIEW content.live_recipe AS
WITH claims_ok AS (
  SELECT rc.version_id, bool_and(e.public_ok) AS ok
    FROM content.recipe_version_claim rc JOIN content.claim_eligibility e ON e.claim_id = rc.claim_id
   GROUP BY rc.version_id
)
SELECT p.recipe_id, p.version_id, r.dish_id, r.variant_id, s.status, p.published_at
  FROM content.recipe_publication p
  JOIN content.recipe r ON r.id = p.recipe_id
  JOIN content.version_state s ON s.version_id = p.version_id
  LEFT JOIN claims_ok co ON co.version_id = p.version_id
 WHERE s.status_rank >= 2 AND coalesce(co.ok, true);

CREATE VIEW content.public_characteristic AS
SELECT vc.*, e.claim_key, e.evidence_status, e.public_label
  FROM content.variant_characteristic vc
  JOIN content.claim_eligibility e ON e.claim_id = vc.claim_id
 WHERE vc.public_state = 'approved' AND e.public_ok AND e.evidence_status <> 'unsupported'
   AND (e.evidence_status = 'disputed') = (vc.typicality = 'disputed');

-- ======================================================================
-- 3. Public surface (the website's role can read only pub)
-- ======================================================================
CREATE VIEW pub.dish WITH (security_barrier) AS
SELECT d.id, d.slug, d.name, d.summary, d.published_at
  FROM content.dish d
 WHERE d.publication_state = 'published' AND d.identity_status = 'approved';

-- a variant is public only while it has at least one live Editorial reviewed recipe (2.6B)
CREATE VIEW pub.variant WITH (security_barrier) AS
SELECT v.id, v.slug, v.name, v.summary, d.slug AS dish_slug, v.dish_id
  FROM content.variant v JOIN pub.dish d ON d.id = v.dish_id
 WHERE v.publication_state = 'published' AND v.identity_status = 'approved'
   AND EXISTS (SELECT 1 FROM content.live_recipe lr WHERE lr.variant_id = v.id);

CREATE VIEW pub.recipe WITH (security_barrier) AS
SELECT r.id, r.slug, d.slug AS dish_slug, pv.slug AS variant_slug, rv.id AS version_id, rv.version_no,
       rv.title, rv.intro, rv.yield_servings, rv.active_min, rv.cooking_min, rv.resting_min, rv.marinating_min,
       rv.total_min, rv.steps_overlap_note, rv.difficulty, rv.scale_min, rv.scale_max, rv.scale_note,
       rv.food_safety_note, lr.status AS verification_status, lr.published_at
  FROM content.live_recipe lr
  JOIN content.recipe_version rv ON rv.id = lr.version_id
  JOIN content.recipe r ON r.id = lr.recipe_id
  JOIN pub.dish d ON d.id = lr.dish_id
  LEFT JOIN pub.variant pv ON pv.id = lr.variant_id
 WHERE lr.variant_id IS NULL OR pv.id IS NOT NULL;

CREATE VIEW pub.recipe_ingredient WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, g.position AS group_position, g.name AS group_name, ri.position,
       i.slug AS ingredient_slug, i.canonical_name, f.slug AS form_slug, f.label AS form, ps.label AS preparation,
       ri.prep_detail, ri.quantity_min, ri.quantity_max, ri.unit_code, gr.grams_min, gr.grams_max,
       gr.is_estimate AS grams_estimated, ri.qualitative_amount, ri.is_optional, ri.alternative_set, ri.line_role, ri.note
  FROM pub.recipe pr
  JOIN content.recipe_ingredient ri ON ri.version_id = pr.version_id
  JOIN content.ingredient_group g ON g.id = ri.group_id
  JOIN content.ingredient i ON i.id = ri.ingredient_id
  LEFT JOIN content.ingredient_form f ON f.id = ri.form_id
  LEFT JOIN content.preparation_state ps ON ps.id = ri.prep_state_id
  LEFT JOIN content.recipe_ingredient_grams gr ON gr.line_id = ri.id;

CREATE VIEW pub.recipe_step WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, s.position, s.instruction, s.timer_seconds, s.timer_label, s.target_temp_c
  FROM pub.recipe pr JOIN content.recipe_step s ON s.version_id = pr.version_id;

CREATE VIEW pub.recipe_step_technique WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, s.position AS step_position, t.slug AS technique_slug, t.label, t.description
  FROM pub.recipe pr
  JOIN content.recipe_step s ON s.version_id = pr.version_id
  JOIN content.recipe_step_technique st ON st.step_id = s.id
  JOIN content.technique t ON t.id = st.technique_id;

CREATE VIEW pub.recipe_equipment WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, e.slug AS equipment_slug, e.label, ve.note
  FROM pub.recipe pr
  JOIN content.recipe_version_equipment ve ON ve.version_id = pr.version_id
  JOIN content.equipment e ON e.id = ve.equipment_id;

CREATE VIEW pub.recipe_allergen WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, a.allergen_code, al.label, a.status
  FROM pub.recipe pr
  JOIN content.version_allergen a ON a.version_id = pr.version_id
  JOIN content.allergen al ON al.code = a.allergen_code;

CREATE VIEW pub.recipe_diet WITH (security_barrier) AS
SELECT pr.slug AS recipe_slug, d.vegetarian, d.egg, d.vegan
  FROM pub.recipe pr JOIN content.version_diet d ON d.version_id = pr.version_id;

CREATE VIEW pub.dish_classification WITH (security_barrier) AS
SELECT d.slug AS dish_slug, t.scheme, t.code, t.label
  FROM pub.dish d
  JOIN content.dish_classification dc ON dc.dish_id = d.id
  JOIN content.classification_term t ON t.scheme = dc.scheme AND t.code = dc.code;

-- only claims approved for publication, still meeting the evidence rules, and attached to public pages
CREATE VIEW pub.claim WITH (security_barrier) AS
SELECT c.claim_key, c.statement, c.kind, c.evidence_status, e.public_label, c.historical_status, c.confidence,
       c.public_review_note AS label_note, d.slug AS dish_slug, v.slug AS variant_slug
  FROM content.claim c
  JOIN content.claim_eligibility e ON e.claim_id = c.id AND e.public_ok
  LEFT JOIN pub.dish d ON d.id = c.dish_id
  LEFT JOIN pub.variant v ON v.id = c.variant_id
 WHERE d.id IS NOT NULL OR v.id IS NOT NULL;

-- interview references and consent records are never public; no_use sources are not shown
CREATE VIEW pub.claim_source WITH (security_barrier) AS
SELECT pc.claim_key, s.source_key, s.source_type, s.title, s.author, s.publisher, s.url, s.doi, s.isbn,
       s.archive_ref, s.published_on, s.published_precision, e.stance, e.locator, g.label AS independence_group
  FROM pub.claim pc
  JOIN content.claim c ON c.claim_key = pc.claim_key
  JOIN content.claim_evidence e ON e.claim_id = c.id
  JOIN content.source s ON s.id = e.source_id
  LEFT JOIN content.claim_evidence_group g ON g.id = e.group_id
 WHERE s.permitted_use <> 'no_use';

CREATE VIEW pub.variant_characteristic WITH (security_barrier) AS
SELECT v.dish_slug, v.slug AS variant_slug, pc.aspect, pc.value_text, pc.typicality, i.slug AS ingredient_slug,
       pc.claim_key, pc.evidence_status, pc.public_label
  FROM content.public_characteristic pc
  JOIN pub.variant v ON v.id = pc.variant_id
  LEFT JOIN content.ingredient i ON i.id = pc.ingredient_id;

CREATE VIEW pub.media WITH (security_barrier) AS
SELECT m.id, m.storage_key, m.creator, m.attribution_text, l.code AS licence_code, l.url AS licence_url,
       m.depicts, m.is_ai_generated, m.ai_disclosure, ml.role, ml.position, ml.caption,
       d.slug AS dish_slug, v.slug AS variant_slug, r.slug AS recipe_slug
  FROM content.media_link ml
  JOIN content.media_asset m ON m.id = ml.media_id
  JOIN content.licence l ON l.code = m.licence_code
  LEFT JOIN pub.dish d ON d.id = ml.dish_id
  LEFT JOIN pub.variant v ON v.id = ml.variant_id
  LEFT JOIN pub.recipe r ON r.id = ml.recipe_id
 WHERE m.public_state = 'approved'
   AND NOT EXISTS (SELECT 1 FROM content.media_problem p WHERE p.media_id = m.id)
   AND (d.id IS NOT NULL OR v.id IS NOT NULL OR r.id IS NOT NULL)
   AND (m.depicts <> 'recipe_result'
        OR (r.version_id = m.recipe_version_id AND r.verification_status = 'kitchen_tested'));

CREATE VIEW pub.map_point WITH (security_barrier) AS
SELECT p.slug AS place_slug, p.name AS place_name, p.lat, p.lng, p.is_historical,
       coalesce(d.slug, v.dish_slug) AS dish_slug, v.slug AS variant_slug, a.role,
       e.evidence_status, e.public_label, c.historical_status
  FROM content.culinary_association a
  JOIN content.place p ON p.id = a.place_id AND p.lat IS NOT NULL AND p.coordinates_verified
  JOIN content.claim c ON c.id = a.claim_id
  JOIN content.claim_eligibility e ON e.claim_id = c.id AND e.public_ok AND e.evidence_status <> 'unsupported'
  LEFT JOIN pub.dish d ON d.id = a.dish_id
  LEFT JOIN pub.variant v ON v.id = a.variant_id
 WHERE d.id IS NOT NULL OR v.id IS NOT NULL;

-- ingredients that public content uses, linked to the recipes that use them (decision 5)
CREATE VIEW content.public_ingredient AS
SELECT ri.ingredient_id AS id
  FROM pub.recipe pr JOIN content.recipe_ingredient ri ON ri.version_id = pr.version_id
UNION
SELECT pc.ingredient_id
  FROM content.public_characteristic pc JOIN pub.variant pv ON pv.id = pc.variant_id
 WHERE pc.ingredient_id IS NOT NULL;

CREATE VIEW pub.ingredient_recipe WITH (security_barrier) AS
SELECT DISTINCT pri.ingredient_slug, pri.canonical_name, pri.form_slug, pr.slug AS recipe_slug, pr.title,
       pr.dish_slug, pr.variant_slug, pri.is_optional
  FROM pub.recipe_ingredient pri JOIN pub.recipe pr ON pr.slug = pri.recipe_slug;

-- ======================================================================
-- 4. Search index (published records only) and live-filtered search
-- ======================================================================
CREATE MATERIALIZED VIEW pub.search_entry AS
WITH entries AS (
  SELECT 'dish'::text AS kind, d.id AS entity_id, d.slug, NULL::text AS parent_slug, NULL::text AS form_slug,
         d.name AS display_name, d.name AS matched_text, 'en'::text AS language, false AS is_ambiguous, NULL::text AS ambiguity_note
    FROM pub.dish d
  UNION ALL
  SELECT 'dish', d.id, d.slug, NULL, NULL, d.name, n.name, n.language, n.is_ambiguous, n.ambiguity_note
    FROM pub.dish d JOIN content.culinary_name n ON n.dish_id = d.id
  UNION ALL
  SELECT 'variant', v.id, v.slug, v.dish_slug, NULL, v.name, v.name, 'en', false, NULL FROM pub.variant v
  UNION ALL
  SELECT 'variant', v.id, v.slug, v.dish_slug, NULL, v.name, n.name, n.language, n.is_ambiguous, n.ambiguity_note
    FROM pub.variant v JOIN content.culinary_name n ON n.variant_id = v.id
  UNION ALL
  SELECT 'variant', v.id, v.slug, v.dish_slug, NULL, v.name, bl.name, 'en', true,
         'Broader regional label: ' || bl.name || ' covers more than one variant'
    FROM content.broader_label bl JOIN content.broader_label_member m ON m.label_id = bl.id
    JOIN pub.variant v ON v.id = m.variant_id
  UNION ALL
  SELECT 'ingredient', i.id, i.slug, NULL, NULL, i.canonical_name, i.canonical_name, 'en', false, NULL
    FROM content.ingredient i JOIN content.public_ingredient pi ON pi.id = i.id
  UNION ALL
  SELECT 'ingredient', i.id, i.slug, NULL, f.slug, i.canonical_name, a.alias, a.language, a.is_ambiguous, a.ambiguity_note
    FROM content.ingredient i JOIN content.public_ingredient pi ON pi.id = i.id
    JOIN content.ingredient_alias a ON a.ingredient_id = i.id
    LEFT JOIN content.ingredient_form f ON f.id = a.form_id
  UNION ALL
  -- ingredient forms (2.6B): "aged raw basmati rice" finds basmati rice in that form
  SELECT 'ingredient', i.id, i.slug, NULL, f.slug, i.canonical_name || ' (' || f.label || ')',
         f.label || ' ' || i.canonical_name, 'en', false, NULL
    FROM content.ingredient i JOIN content.public_ingredient pi ON pi.id = i.id
    JOIN content.ingredient_form f ON f.ingredient_id = i.id
)
SELECT row_number() OVER () AS entry_id, e.*, content.search_key(e.matched_text) AS match_key,
       to_tsvector('simple', content.search_key(e.matched_text)) AS tsv
  FROM entries e;

CREATE UNIQUE INDEX search_entry_uq ON pub.search_entry (kind, entity_id, coalesce(form_slug,''), match_key, language);
CREATE INDEX search_entry_tsv ON pub.search_entry USING gin (tsv);
CREATE INDEX search_entry_trgm ON pub.search_entry USING gin (match_key ext.gin_trgm_ops);
CREATE INDEX search_entry_key ON pub.search_entry (match_key);

CREATE FUNCTION content.refresh_search() RETURNS void LANGUAGE sql AS $$
  REFRESH MATERIALIZED VIEW pub.search_entry $$;

-- Results are re-checked against the live public views, so a withdrawn or revoked record never
-- appears even before the index is refreshed (2.6B).
CREATE FUNCTION pub.search(q text, lim int DEFAULT 20)
RETURNS TABLE (kind text, slug text, parent_slug text, form_slug text, display_name text, matched_text text,
               is_ambiguous boolean, ambiguity_note text, match_type text, score real)
LANGUAGE sql STABLE AS $$
  WITH k AS (SELECT content.search_key(q) AS key),
  tq AS (SELECT to_tsquery('simple', string_agg(quote_literal(w) || ':*', ' & ')) AS query
           FROM k, regexp_split_to_table(k.key, ' ') AS w WHERE w <> ''),
  hits AS (
    SELECT e.*, 'exact'::text AS match_type, 1.0::real AS score
      FROM pub.search_entry e, k WHERE e.match_key = k.key
    UNION ALL
    SELECT e.*, 'words', (0.6 + ts_rank(e.tsv, tq.query))::real
      FROM pub.search_entry e, tq WHERE e.tsv @@ tq.query
    UNION ALL
    SELECT e.*, 'similar', similarity(e.match_key, k.key)
      FROM pub.search_entry e, k WHERE e.match_key % k.key
  ),
  live AS (
    SELECT h.* FROM hits h
     WHERE (h.kind = 'dish'       AND EXISTS (SELECT 1 FROM pub.dish d WHERE d.id = h.entity_id))
        OR (h.kind = 'variant'    AND EXISTS (SELECT 1 FROM pub.variant v WHERE v.id = h.entity_id))
        OR (h.kind = 'ingredient' AND EXISTS (SELECT 1 FROM content.public_ingredient pi WHERE pi.id = h.entity_id))
  ),
  best AS (
    SELECT DISTINCT ON (l.kind, l.entity_id, coalesce(l.form_slug,'')) l.*
      FROM live l ORDER BY l.kind, l.entity_id, coalesce(l.form_slug,''), l.score DESC
  )
  SELECT b.kind, b.slug, b.parent_slug, b.form_slug, b.display_name, b.matched_text, b.is_ambiguous, b.ambiguity_note,
         b.match_type, b.score
    FROM best b ORDER BY b.score DESC, b.display_name LIMIT least(greatest(lim, 1), 50)
$$;

-- ======================================================================
-- 5. Comparison (2.6B): 2 or 3 distinct public variants of the same dish
-- ======================================================================
CREATE FUNCTION pub.compare_characteristics(p_dish text, p_variants text[])
RETURNS TABLE (aspect text, variant_slug text, value_text text, typicality text,
               evidence_label text, claim_key text, basis text)
LANGUAGE plpgsql STABLE AS $$
#variable_conflict use_column
DECLARE n int; missing text;
BEGIN
  SELECT count(DISTINCT x) INTO n FROM unnest(p_variants) x;
  IF n NOT BETWEEN 2 AND 3 OR n <> cardinality(p_variants) THEN
    RAISE EXCEPTION 'choose two or three different variants' USING ERRCODE = '22023';
  END IF;
  SELECT string_agg(x, ', ') INTO missing FROM unnest(p_variants) x
   WHERE NOT EXISTS (SELECT 1 FROM pub.variant v WHERE v.slug = x AND v.dish_slug = p_dish);
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'not public variants of %: %', p_dish, missing USING ERRCODE = '22023';
  END IF;
  RETURN QUERY
  WITH vs AS (SELECT v.id, v.slug FROM pub.variant v WHERE v.dish_slug = p_dish AND v.slug = ANY (p_variants)),
  aspects AS (SELECT DISTINCT pc.aspect FROM content.public_characteristic pc JOIN vs ON vs.id = pc.variant_id)
  SELECT a.aspect, vs.slug,
         coalesce(pc.value_text, 'No source found'), coalesce(pc.typicality, 'missing'),
         coalesce(pc.public_label, 'Missing'), pc.claim_key, 'typical characteristic (sourced)'::text
    FROM aspects a CROSS JOIN vs
    LEFT JOIN content.public_characteristic pc ON pc.variant_id = vs.id AND pc.aspect = a.aspect
   ORDER BY a.aspect, array_position(p_variants, vs.slug), pc.typicality;
END $$;

-- recipe facts, kept apart from typical characteristics. Canonical ingredient plus form:
-- same ingredient in another form is "related", never "exact" (2.6B).
CREATE FUNCTION pub.compare_recipe_ingredients(p_recipes text[])
RETURNS TABLE (ingredient text, recipe_slug text, presence text, forms text, comparison_state text, basis text)
LANGUAGE plpgsql STABLE AS $$
#variable_conflict use_column
DECLARE n int; n_dish int; n_var int; missing text;
BEGIN
  SELECT count(DISTINCT x) INTO n FROM unnest(p_recipes) x;
  IF n NOT BETWEEN 2 AND 3 OR n <> cardinality(p_recipes) THEN
    RAISE EXCEPTION 'choose two or three different recipes' USING ERRCODE = '22023';
  END IF;
  SELECT string_agg(x, ', ') INTO missing FROM unnest(p_recipes) x
   WHERE NOT EXISTS (SELECT 1 FROM pub.recipe r WHERE r.slug = x);
  IF missing IS NOT NULL THEN RAISE EXCEPTION 'not public recipes: %', missing USING ERRCODE = '22023'; END IF;
  SELECT count(DISTINCT dish_slug), count(DISTINCT variant_slug) FILTER (WHERE variant_slug IS NOT NULL)
    INTO n_dish, n_var FROM pub.recipe WHERE slug = ANY (p_recipes);
  IF n_dish <> 1 THEN RAISE EXCEPTION 'recipes must belong to the same dish' USING ERRCODE = '22023'; END IF;
  IF n_var <> n THEN RAISE EXCEPTION 'each recipe must represent a different regional variant' USING ERRCODE = '22023'; END IF;
  RETURN QUERY
  WITH lines AS (
    SELECT pri.recipe_slug, i.id AS ingredient_id, i.canonical_name,
           bool_and(pri.is_optional) AS only_optional, bool_and(pri.alternative_set IS NOT NULL) AS only_alternative,
           array_agg(DISTINCT coalesce(pri.form_slug, '-') ORDER BY coalesce(pri.form_slug, '-')) AS form_set
      FROM pub.recipe_ingredient pri JOIN content.ingredient i ON i.slug = pri.ingredient_slug
     WHERE pri.recipe_slug = ANY (p_recipes) AND pri.line_role = 'eaten'
     GROUP BY pri.recipe_slug, i.id, i.canonical_name
  ),
  ing AS (SELECT DISTINCT ingredient_id, canonical_name FROM lines),
  rel AS (
    SELECT ingredient_a AS a, ingredient_b AS b FROM content.ingredient_relation WHERE relation = 'related'
    UNION ALL SELECT ingredient_b, ingredient_a FROM content.ingredient_relation WHERE relation = 'related'
  ),
  cell AS (
    SELECT ing.ingredient_id, ing.canonical_name, rs.slug, l.form_set,
      CASE WHEN l.recipe_slug IS NOT NULL AND l.only_optional THEN 'optional'
           WHEN l.recipe_slug IS NOT NULL AND l.only_alternative THEN 'one_of_alternatives'
           WHEN l.recipe_slug IS NOT NULL THEN 'present'
           WHEN EXISTS (SELECT 1 FROM rel JOIN lines l2 ON l2.ingredient_id = rel.b
                         WHERE rel.a = ing.ingredient_id AND l2.recipe_slug = rs.slug) THEN 'related_ingredient_used'
           ELSE 'absent' END AS presence
      FROM ing CROSS JOIN unnest(p_recipes) AS rs(slug)
      LEFT JOIN lines l ON l.ingredient_id = ing.ingredient_id AND l.recipe_slug = rs.slug
  ),
  judged AS (
    SELECT c.*,
      CASE WHEN bool_and(c.presence = 'present') OVER w
                AND min(c.form_set::text) OVER w = max(c.form_set::text) OVER w THEN 'exact'
           WHEN bool_and(c.presence <> 'absent') OVER w THEN 'related'
           ELSE 'different' END AS state
      FROM cell c
    WINDOW w AS (PARTITION BY c.ingredient_id)
  )
  SELECT j.canonical_name, j.slug, j.presence, array_to_string(j.form_set, ', '), j.state, 'recipe (this version)'::text
    FROM judged j ORDER BY j.canonical_name, array_position(p_recipes, j.slug);
END $$;

-- ======================================================================
-- 6. Geography: approved, sourced associations only; legends never placed on the map
-- ======================================================================
CREATE FUNCTION pub.dishes_for_place(p_place text)
RETURNS TABLE (dish_slug text, variant_slug text, place_name text, place_match text,
               role text, evidence_label text, historical_status text)
LANGUAGE sql STABLE AS $$
  WITH RECURSIVE root AS (SELECT id FROM content.place WHERE slug = p_place),
  down(id, how) AS (
    SELECT id, 'this place'::text FROM root
    UNION
    SELECT pl.from_place_id, 'inside it' FROM content.place_link pl JOIN down ON pl.to_place_id = down.id
     WHERE pl.link_type = 'contained_in' AND pl.valid_to_year IS NULL
  ),
  linked AS (
    SELECT id, how FROM down
    UNION
    SELECT CASE WHEN pl.from_place_id = r.id THEN pl.to_place_id ELSE pl.from_place_id END,
           CASE pl.link_type WHEN 'overlaps' THEN 'overlapping area' ELSE 'historically related' END
      FROM content.place_link pl, root r
     WHERE pl.link_type IN ('overlaps','historically_related_to') AND r.id IN (pl.from_place_id, pl.to_place_id)
  )
  SELECT coalesce(d.slug, v.dish_slug), v.slug, p.name, l.how, a.role, e.public_label, c.historical_status
    FROM linked l
    JOIN content.place p ON p.id = l.id
    JOIN content.culinary_association a ON a.place_id = p.id
    JOIN content.claim c ON c.id = a.claim_id
    JOIN content.claim_eligibility e ON e.claim_id = c.id AND e.public_ok AND e.evidence_status <> 'unsupported'
    LEFT JOIN pub.dish d ON d.id = a.dish_id
    LEFT JOIN pub.variant v ON v.id = a.variant_id
   WHERE d.id IS NOT NULL OR v.id IS NOT NULL
$$;
