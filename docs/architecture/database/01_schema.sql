-- Dishverse proposed schema (Phase 2.6B design). PostgreSQL 16.
-- Runs as dv_owner after 00_bootstrap.sql. Checked in a disposable local database only. Not a migration.





SET search_path = content, ext, pg_catalog;

-- ---------- helpers ----------
CREATE FUNCTION content.slug_ok(s text) RETURNS boolean
  LANGUAGE sql IMMUTABLE PARALLEL SAFE SET search_path = pg_catalog
  AS $$ SELECT s ~ '^[a-z0-9]+(-[a-z0-9]+)*$' AND length(s) <= 80 $$;

-- Search key: Unicode NFC, lower case, Latin accents removed, zero-width joiners removed,
-- spaces collapsed. Devanagari is kept as written (no automatic transliteration).
CREATE FUNCTION content.search_key(t text) RETURNS text
  LANGUAGE sql IMMUTABLE PARALLEL SAFE SET search_path = pg_catalog
  AS $$ SELECT btrim(regexp_replace(
           regexp_replace(lower(ext.unaccent('ext.unaccent'::regdictionary, normalize(t, NFC))),
                          '[\u200c\u200d]', '', 'g'),
           '\s+', ' ', 'g')) $$;

-- ---------- people who edit (attribution only; not user accounts) ----------
CREATE TABLE content.editor (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  display_name  text NOT NULL UNIQUE,
  created_at    timestamptz NOT NULL DEFAULT now()
);

-- ---------- controlled vocabularies that editors extend ----------
CREATE TABLE content.unit (
  code          text PRIMARY KEY CHECK (code ~ '^[a-z_]+$'),
  label         text NOT NULL,
  dimension     text NOT NULL CHECK (dimension IN ('mass','volume','count','length','drops')),
  to_base       numeric(14,6),              -- grams for mass, millilitres for volume; NULL when not convertible
  base_is_estimate boolean NOT NULL DEFAULT false,
  CHECK ((dimension IN ('mass','volume')) = (to_base IS NOT NULL))
);

CREATE TABLE content.allergen (
  code          text PRIMARY KEY CHECK (code ~ '^[a-z_]+$'),
  label         text NOT NULL,
  note          text
);

CREATE TABLE content.preparation_state (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  label         text NOT NULL
);

CREATE TABLE content.technique (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  label         text NOT NULL,
  description   text
);

CREATE TABLE content.equipment (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  label         text NOT NULL
);

CREATE TABLE content.licence (
  code              text PRIMARY KEY,             -- e.g. CC-BY-SA-4.0, ALL-RIGHTS-RESERVED, CC0-1.0
  label             text NOT NULL,
  url               text,
  allows_commercial boolean NOT NULL,
  requires_attribution boolean NOT NULL,
  share_alike       boolean NOT NULL DEFAULT false,
  allows_derivatives boolean NOT NULL
);

-- meal and course classification (traceability gap closed in 2.6B)
CREATE TABLE content.classification_term (
  scheme        text NOT NULL CHECK (scheme IN ('course','meal')),
  code          text NOT NULL CHECK (code ~ '^[a-z_]+$'),
  label         text NOT NULL,
  PRIMARY KEY (scheme, code)
);

-- ---------- culinary identities ----------
CREATE TABLE content.dish_family (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  name          text NOT NULL,
  description   text,
  is_neutral_grouping boolean NOT NULL DEFAULT false,   -- e.g. "Rice dishes": no ancestry claim
  publication_state text NOT NULL DEFAULT 'draft' CHECK (publication_state IN ('draft','published','withdrawn')),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE content.dish (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  name          text NOT NULL,
  name_key      text GENERATED ALWAYS AS (content.search_key(name)) STORED,
  summary       text,
  identity_status text NOT NULL DEFAULT 'provisional'
                CHECK (identity_status IN ('approved','provisional','unresolved','rejected')),
  publication_state text NOT NULL DEFAULT 'draft' CHECK (publication_state IN ('draft','published','withdrawn')),
  published_at  timestamptz,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  CHECK (publication_state <> 'published' OR (identity_status = 'approved' AND published_at IS NOT NULL))
);
-- two dishes may not share a primary name; shared alias text is handled as ambiguity
CREATE UNIQUE INDEX dish_name_key_uq ON content.dish (name_key);

CREATE TABLE content.dish_family_member (
  family_id     bigint NOT NULL REFERENCES content.dish_family(id) ON DELETE RESTRICT,
  dish_id       bigint NOT NULL REFERENCES content.dish(id) ON DELETE RESTRICT,
  PRIMARY KEY (family_id, dish_id)
);
CREATE INDEX ON content.dish_family_member (dish_id);

CREATE TABLE content.variant (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dish_id       bigint NOT NULL REFERENCES content.dish(id) ON DELETE RESTRICT,
  slug          text NOT NULL CHECK (content.slug_ok(slug)),
  name          text NOT NULL,
  name_key      text GENERATED ALWAYS AS (content.search_key(name)) STORED,
  summary       text,
  identity_status text NOT NULL DEFAULT 'provisional'
                CHECK (identity_status IN ('approved','provisional','rejected')),
  publication_state text NOT NULL DEFAULT 'draft' CHECK (publication_state IN ('draft','published','withdrawn')),
  published_at  timestamptz,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (dish_id, slug),
  UNIQUE (dish_id, name_key),
  UNIQUE (id, dish_id),                 -- target of composite FKs: "this variant belongs to that dish"
  CHECK (publication_state <> 'published' OR (identity_status = 'approved' AND published_at IS NOT NULL))
);

-- the four-part regional variant test, recorded per criterion
CREATE TABLE content.variant_criterion (
  variant_id    bigint NOT NULL REFERENCES content.variant(id) ON DELETE CASCADE,
  criterion     smallint NOT NULL CHECK (criterion BETWEEN 1 AND 4),
  result        text NOT NULL CHECK (result IN ('pass','partial','fail','unresolved')),
  rationale     text NOT NULL,
  assessed_by   bigint REFERENCES content.editor(id),
  assessed_at   timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (variant_id, criterion)
);

-- broader regional labels (Malabar, Arcot): grouping only, no standalone V1 page
CREATE TABLE content.broader_label (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dish_id       bigint NOT NULL REFERENCES content.dish(id) ON DELETE RESTRICT,
  name          text NOT NULL,
  name_key      text GENERATED ALWAYS AS (content.search_key(name)) STORED,
  note          text,
  UNIQUE (dish_id, name_key)
);
CREATE TABLE content.broader_label_member (
  label_id      bigint NOT NULL REFERENCES content.broader_label(id) ON DELETE CASCADE,
  variant_id    bigint NOT NULL REFERENCES content.variant(id) ON DELETE RESTRICT,
  PRIMARY KEY (label_id, variant_id)
);

CREATE TABLE content.dish_classification (
  dish_id       bigint NOT NULL REFERENCES content.dish(id) ON DELETE CASCADE,
  scheme        text NOT NULL,
  code          text NOT NULL,
  PRIMARY KEY (dish_id, scheme, code),
  FOREIGN KEY (scheme, code) REFERENCES content.classification_term(scheme, code) ON DELETE RESTRICT
);

-- other names of families, dishes and variants
CREATE TABLE content.culinary_name (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  family_id     bigint REFERENCES content.dish_family(id) ON DELETE CASCADE,
  dish_id       bigint REFERENCES content.dish(id) ON DELETE CASCADE,
  variant_id    bigint REFERENCES content.variant(id) ON DELETE CASCADE,
  name          text NOT NULL,
  name_key      text GENERATED ALWAYS AS (content.search_key(name)) STORED,
  language      text NOT NULL CHECK (language ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'),   -- BCP 47
  script        text NOT NULL CHECK (script ~ '^[A-Z][a-z]{3}$'),                     -- ISO 15924
  kind          text NOT NULL CHECK (kind IN ('alternative_name','spelling','translation','transliteration','regional_name')),
  is_ambiguous  boolean NOT NULL DEFAULT false,
  ambiguity_note text,
  CHECK (num_nonnulls(family_id, dish_id, variant_id) = 1),
  CHECK (NOT is_ambiguous OR ambiguity_note IS NOT NULL)
);
CREATE UNIQUE INDEX culinary_name_uq ON content.culinary_name
  (coalesce(family_id,0), coalesce(dish_id,0), coalesce(variant_id,0), name_key, language);
CREATE INDEX culinary_name_key_idx ON content.culinary_name (name_key);
