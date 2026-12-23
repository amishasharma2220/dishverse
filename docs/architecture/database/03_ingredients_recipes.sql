SET search_path = content, ext, pg_catalog;

-- ---------- ingredients ----------
CREATE TABLE content.ingredient (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  canonical_name text NOT NULL,
  kind          text NOT NULL DEFAULT 'single' CHECK (kind IN ('single','composite','bundle')),
  -- composite: a blend whose make-up may be undeclared (garam masala, attar)
  composition_declared boolean NOT NULL DEFAULT false,
  animal_origin text NOT NULL DEFAULT 'unknown'
                CHECK (animal_origin IN ('none','meat','fish_seafood','egg','dairy','honey','unknown')),
  -- 'complete' means every allergen has been considered; absence of a 'contains' row then means "does not contain"
  allergen_profile text NOT NULL DEFAULT 'incomplete' CHECK (allergen_profile IN ('complete','incomplete')),
  description   text,
  CHECK (kind <> 'single' OR NOT composition_declared),
  CHECK (NOT (kind = 'composite' AND NOT composition_declared AND allergen_profile = 'complete'))
);
ALTER TABLE content.claim ADD FOREIGN KEY (ingredient_id) REFERENCES content.ingredient(id) ON DELETE RESTRICT;

CREATE TABLE content.ingredient_form (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ingredient_id bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  slug          text NOT NULL CHECK (content.slug_ok(slug)),
  label         text NOT NULL,
  UNIQUE (ingredient_id, slug),
  UNIQUE (id, ingredient_id)
);

CREATE TABLE content.ingredient_alias (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ingredient_id bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  form_id       bigint,
  alias         text NOT NULL,
  alias_key     text GENERATED ALWAYS AS (content.search_key(alias)) STORED,
  language      text NOT NULL CHECK (language ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'),
  script        text NOT NULL CHECK (script ~ '^[A-Z][a-z]{3}$'),
  region        text,                    -- e.g. IN, GB: where the usage applies
  is_ambiguous  boolean NOT NULL DEFAULT false,
  ambiguity_note text,
  FOREIGN KEY (form_id, ingredient_id) REFERENCES content.ingredient_form(id, ingredient_id),
  CHECK (NOT is_ambiguous OR ambiguity_note IS NOT NULL),
  UNIQUE (ingredient_id, alias_key, language)
);
CREATE INDEX ingredient_alias_key_idx ON content.ingredient_alias (alias_key);

CREATE TABLE content.ingredient_relation (
  ingredient_a  bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  ingredient_b  bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  relation      text NOT NULL CHECK (relation IN ('related','commonly_confused')),
  note          text NOT NULL,
  CHECK (ingredient_a < ingredient_b),   -- stored once, read both ways
  PRIMARY KEY (ingredient_a, ingredient_b, relation)
);

CREATE TABLE content.ingredient_component (       -- declared make-up of a composite or bundle
  composite_id  bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  component_id  bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE RESTRICT,
  CHECK (composite_id <> component_id),
  PRIMARY KEY (composite_id, component_id)
);

-- form_id NULL: applies to every form; a form row adds allergens for that form only (2.6B)
CREATE TABLE content.ingredient_allergen (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ingredient_id bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  form_id       bigint,
  allergen_code text NOT NULL REFERENCES content.allergen(code),
  status        text NOT NULL CHECK (status IN ('contains','may_contain')),
  basis         text NOT NULL,
  FOREIGN KEY (form_id, ingredient_id) REFERENCES content.ingredient_form(id, ingredient_id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX ingredient_allergen_uq ON content.ingredient_allergen (ingredient_id, coalesce(form_id,0), allergen_code);

-- ingredient-specific conversions for volume and count units (2.6B). Never guessed: no row, no grams.
CREATE TABLE content.ingredient_unit_conversion (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ingredient_id bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE CASCADE,
  form_id       bigint,
  unit_code     text NOT NULL REFERENCES content.unit(code),
  grams_per_unit numeric(12,4) NOT NULL CHECK (grams_per_unit > 0),
  is_estimate   boolean NOT NULL DEFAULT true,
  basis         text NOT NULL,                -- "weighed 3 times, Dishverse kitchen" or a source key
  source_id     bigint REFERENCES content.source(id) ON DELETE RESTRICT,
  FOREIGN KEY (form_id, ingredient_id) REFERENCES content.ingredient_form(id, ingredient_id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX ingredient_unit_conversion_uq ON content.ingredient_unit_conversion (ingredient_id, coalesce(form_id,0), unit_code);

-- ---------- typical characteristics of a variant (sourced, not recipe facts) ----------
CREATE TABLE content.variant_characteristic (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  variant_id    bigint NOT NULL REFERENCES content.variant(id) ON DELETE CASCADE,
  aspect        text NOT NULL CHECK (aspect IN ('rice','protein','method','cooking_liquid','distinctive_addition',
                                                'heat_level','fat','tomato','accompaniment','occasion','texture','other')),
  ingredient_id bigint REFERENCES content.ingredient(id) ON DELETE RESTRICT,
  value_text    text NOT NULL,
  typicality    text NOT NULL CHECK (typicality IN ('typical','common_alternative','optional','disputed')),
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE RESTRICT,
  -- explicit publication eligibility (2.6B); set only through content.approve_characteristic_for_publication
  public_state  text NOT NULL DEFAULT 'not_public' CHECK (public_state IN ('not_public','approved')),
  public_reviewed_by bigint REFERENCES content.editor(id),
  public_reviewed_at timestamptz,
  CHECK (public_state = 'not_public' OR (public_reviewed_by IS NOT NULL AND public_reviewed_at IS NOT NULL))
);
CREATE INDEX ON content.variant_characteristic (variant_id, aspect);

-- ---------- recipes ----------
CREATE TABLE content.recipe (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  dish_id       bigint NOT NULL REFERENCES content.dish(id) ON DELETE RESTRICT,
  variant_id    bigint,
  created_at    timestamptz NOT NULL DEFAULT now(),
  -- optional variant, but if present it must belong to the recipe's dish
  FOREIGN KEY (variant_id, dish_id) REFERENCES content.variant(id, dish_id) ON DELETE RESTRICT,
  UNIQUE (id, dish_id)
);
CREATE INDEX ON content.recipe (dish_id);
CREATE INDEX ON content.recipe (variant_id);

CREATE TABLE content.recipe_version (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  recipe_id       bigint NOT NULL REFERENCES content.recipe(id) ON DELETE RESTRICT,
  version_no      integer NOT NULL CHECK (version_no >= 1),
  based_on_version_id bigint REFERENCES content.recipe_version(id),
  title           text NOT NULL,
  intro           text,
  yield_servings  smallint CHECK (yield_servings > 0),
  active_min      smallint CHECK (active_min >= 0),
  cooking_min     smallint CHECK (cooking_min >= 0),
  resting_min     smallint CHECK (resting_min >= 0),
  marinating_min  integer  CHECK (marinating_min >= 0),
  total_min       integer  CHECK (total_min >= 0),
  steps_overlap_note text,                    -- explains a total shorter than the sum
  difficulty      text CHECK (difficulty IN ('easy','medium','hard')),
  scale_min       numeric(4,2) CHECK (scale_min > 0),
  scale_max       numeric(4,2),
  scale_note      text,
  food_safety_note text,
  change_summary  text,                       -- what changed from based_on_version
  locked_at       timestamptz,                -- NULL = editable draft; set = content frozen forever
  locked_by       bigint REFERENCES content.editor(id),
  created_at      timestamptz NOT NULL DEFAULT now(),
  UNIQUE (recipe_id, version_no),
  UNIQUE (id, recipe_id),
  CHECK (scale_max IS NULL OR scale_min IS NULL OR scale_max >= scale_min),
  CHECK (locked_at IS NULL OR locked_by IS NOT NULL),
  CHECK (based_on_version_id IS NULL OR change_summary IS NOT NULL)
);

CREATE TABLE content.ingredient_group (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  version_id    bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE CASCADE,
  position      smallint NOT NULL CHECK (position >= 1),
  name          text NOT NULL,
  UNIQUE (version_id, position),
  UNIQUE (id, version_id)
);

CREATE TABLE content.recipe_ingredient (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  version_id      bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE CASCADE,
  group_id        bigint NOT NULL,
  position        smallint NOT NULL CHECK (position >= 1),
  ingredient_id   bigint NOT NULL REFERENCES content.ingredient(id) ON DELETE RESTRICT,
  form_id         bigint,
  prep_state_id   bigint REFERENCES content.preparation_state(id),
  prep_detail     text,                       -- "soaked 30 min", "5 cm pieces"
  quantity_min    numeric(12,4) CHECK (quantity_min > 0),
  quantity_max    numeric(12,4),
  unit_code       text REFERENCES content.unit(code),
  qualitative_amount text CHECK (qualitative_amount IN ('to_taste','as_needed','for_frying','for_garnish')),
  is_optional     boolean NOT NULL DEFAULT false,
  alternative_set smallint CHECK (alternative_set >= 1),   -- lines sharing a number: use one of them
  line_role       text NOT NULL DEFAULT 'eaten' CHECK (line_role IN ('eaten','not_eaten_contact')),  -- e.g. dough seal
  note            text,
  FOREIGN KEY (group_id, version_id) REFERENCES content.ingredient_group(id, version_id) ON DELETE CASCADE,
  FOREIGN KEY (form_id, ingredient_id) REFERENCES content.ingredient_form(id, ingredient_id),
  UNIQUE (group_id, position),
  CHECK (quantity_max IS NULL OR (quantity_min IS NOT NULL AND quantity_max >= quantity_min)),
  CHECK ((quantity_min IS NULL) = (unit_code IS NULL)),
  CHECK (quantity_min IS NOT NULL OR qualitative_amount IS NOT NULL OR is_optional)
);
CREATE INDEX ON content.recipe_ingredient (version_id);
CREATE INDEX ON content.recipe_ingredient (ingredient_id);

CREATE TABLE content.recipe_step (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  version_id    bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE CASCADE,
  position      smallint NOT NULL CHECK (position >= 1),
  instruction   text NOT NULL,
  timer_seconds integer CHECK (timer_seconds > 0),
  timer_label   text,
  target_temp_c numeric(5,1),                 -- e.g. a food-safety core temperature
  UNIQUE (version_id, position),
  CHECK (timer_seconds IS NULL OR timer_label IS NOT NULL)
);

CREATE TABLE content.recipe_step_technique (
  step_id       bigint NOT NULL REFERENCES content.recipe_step(id) ON DELETE CASCADE,
  technique_id  bigint NOT NULL REFERENCES content.technique(id) ON DELETE RESTRICT,
  PRIMARY KEY (step_id, technique_id)
);

CREATE TABLE content.recipe_version_equipment (
  version_id    bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE CASCADE,
  equipment_id  bigint NOT NULL REFERENCES content.equipment(id) ON DELETE RESTRICT,
  note          text,
  PRIMARY KEY (version_id, equipment_id)
);

-- which claims a version relies on; drives the Source verified check
CREATE TABLE content.recipe_version_claim (
  version_id    bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE CASCADE,
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE RESTRICT,
  reliance      text NOT NULL CHECK (reliance IN ('characteristic','optional_feature')),
  PRIMARY KEY (version_id, claim_id)
);

-- ---------- verification (one event per step; status is derived) ----------
-- Required record content (2.6B). An empty or partial checklist or kitchen log cannot pass.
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

CREATE TABLE content.verification_event (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  version_id    bigint NOT NULL REFERENCES content.recipe_version(id) ON DELETE RESTRICT,
  step          text NOT NULL CHECK (step IN ('source_verified','editorial_reviewed','kitchen_tested')),
  outcome       text NOT NULL CHECK (outcome IN ('passed','failed','revoked')),
  performed_by  bigint NOT NULL REFERENCES content.editor(id),
  performed_at  timestamptz NOT NULL DEFAULT now(),
  is_self_review boolean NOT NULL DEFAULT false,
  checklist     jsonb,                        -- editorial checklist answers (selective JSONB)
  kitchen_log   jsonb,                        -- date cooked, servings, observed times, problems
  note          text NOT NULL,
  CHECK (step <> 'kitchen_tested' OR outcome <> 'passed' OR content.kitchen_log_complete(kitchen_log)),
  CHECK (step <> 'editorial_reviewed' OR outcome <> 'passed' OR content.checklist_complete(checklist)),
  CHECK (length(btrim(note)) >= 5)
);
CREATE INDEX ON content.verification_event (version_id, step, performed_at DESC);

-- ---------- cultural review (separate from verification) ----------
CREATE TABLE content.cultural_review (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  variant_id    bigint REFERENCES content.variant(id) ON DELETE RESTRICT,
  version_id    bigint REFERENCES content.recipe_version(id) ON DELETE RESTRICT,
  reviewer_name text NOT NULL,
  relationship_to_cuisine text NOT NULL,
  review_level  text NOT NULL CHECK (review_level IN ('community_member','subject_expert')),
  consent_to_credit boolean NOT NULL,
  consent_recorded_at timestamptz NOT NULL,
  reviewed_on   date NOT NULL,
  outcome       text NOT NULL CHECK (outcome IN ('endorsed','endorsed_with_changes','not_endorsed')),
  notes         text,
  CHECK (num_nonnulls(variant_id, version_id) = 1)
);

-- ---------- media ----------
CREATE TABLE content.media_asset (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  storage_key   text UNIQUE,                  -- image host id once uploaded
  source_url    text CHECK (source_url IS NULL OR source_url ~ '^https?://'),
  creator       text NOT NULL,
  licence_code  text NOT NULL REFERENCES content.licence(code),
  attribution_text text NOT NULL,
  captured_on   date,
  retrieved_on  date,
  depicts       text NOT NULL CHECK (depicts IN ('documentary_dish','recipe_result','illustration','place','ingredient')),
  is_ai_generated boolean NOT NULL DEFAULT false,
  recipe_version_id bigint REFERENCES content.recipe_version(id) ON DELETE RESTRICT,
  rights_check  text NOT NULL DEFAULT 'pending' CHECK (rights_check IN ('pending','cleared','rejected')),
  flags         text[] NOT NULL DEFAULT '{}'
                CHECK (flags <@ ARRAY['branding','identifiable_person','authorship_doubt','low_resolution']::text[]),
  edit_note     text,                         -- crops etc.; required for share-alike edits
  is_edited     boolean NOT NULL DEFAULT false,
  ai_disclosure text,                         -- visible label text for AI illustrations
  -- explicit publication eligibility (2.6B); set only through content.approve_media_for_publication
  public_state  text NOT NULL DEFAULT 'not_public' CHECK (public_state IN ('not_public','approved')),
  public_reviewed_by bigint REFERENCES content.editor(id),
  public_reviewed_at timestamptz,
  CHECK (NOT is_ai_generated OR depicts = 'illustration'),
  CHECK (NOT is_ai_generated OR ai_disclosure IS NOT NULL),
  CHECK (NOT is_edited OR edit_note IS NOT NULL),
  CHECK (public_state = 'not_public' OR (public_reviewed_by IS NOT NULL AND public_reviewed_at IS NOT NULL)),
  CHECK ((depicts = 'recipe_result') = (recipe_version_id IS NOT NULL))
);

CREATE TABLE content.media_link (
  media_id      bigint NOT NULL REFERENCES content.media_asset(id) ON DELETE CASCADE,
  dish_id       bigint REFERENCES content.dish(id) ON DELETE CASCADE,
  variant_id    bigint REFERENCES content.variant(id) ON DELETE CASCADE,
  recipe_id     bigint REFERENCES content.recipe(id) ON DELETE CASCADE,
  role          text NOT NULL CHECK (role IN ('hero','gallery','inline')),
  position      smallint NOT NULL DEFAULT 1,
  caption       text NOT NULL,
  CHECK (num_nonnulls(dish_id, variant_id, recipe_id) = 1)
);
CREATE UNIQUE INDEX media_link_uq ON content.media_link
  (media_id, coalesce(dish_id,0), coalesce(variant_id,0), coalesce(recipe_id,0));

-- ---------- publication: the public site follows this pointer, never "the latest version" ----------
CREATE TABLE content.recipe_publication (
  recipe_id     bigint PRIMARY KEY REFERENCES content.recipe(id) ON DELETE RESTRICT,
  version_id    bigint NOT NULL,
  published_at  timestamptz NOT NULL DEFAULT now(),
  published_by  bigint NOT NULL REFERENCES content.editor(id),
  FOREIGN KEY (version_id, recipe_id) REFERENCES content.recipe_version(id, recipe_id)
);

CREATE TABLE audit.publication_event (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  entity        text NOT NULL CHECK (entity IN ('dish','variant','recipe','dish_family','claim','characteristic','media')),
  entity_id     bigint NOT NULL,
  action        text NOT NULL CHECK (action IN ('publish','replace','withdraw','approve','unapprove','auto_withdraw')),
  version_id    bigint,
  previous_version_id bigint,
  reason        text NOT NULL,
  performed_by  bigint NOT NULL REFERENCES content.editor(id),
  performed_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE audit.change_log (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  table_name    text NOT NULL,
  row_id        bigint,
  action        text NOT NULL CHECK (action IN ('INSERT','UPDATE','DELETE','CORRECTION')),
  changed_by    text NOT NULL DEFAULT current_user,
  editor_id     bigint,
  reason        text,
  old_row       jsonb,
  new_row       jsonb,
  changed_at    timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ON audit.change_log (table_name, row_id, changed_at DESC);
