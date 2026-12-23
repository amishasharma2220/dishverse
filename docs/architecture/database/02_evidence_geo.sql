SET search_path = content, ext, pg_catalog;

-- ---------- sources ----------
CREATE TABLE content.source (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  source_key      text NOT NULL UNIQUE CHECK (source_key ~ '^S[0-9]{2,5}$'),
  source_type     text NOT NULL CHECK (source_type IN
                   ('web_page','news_article','official_page','book','book_chapter','journal_article',
                    'archive_record','interview','wiki','dataset','cookbook')),
  title           text NOT NULL,
  author          text,
  publisher       text,
  url             text CHECK (url IS NULL OR url ~ '^https?://'),
  doi             text CHECK (doi IS NULL OR doi ~ '^10\.[0-9]{4,9}/\S+$'),
  isbn            text CHECK (isbn IS NULL OR isbn ~ '^(97[89])?[0-9]{9}[0-9X]$'),
  archive_ref     text,          -- archive, collection and item reference
  interview_ref   text,          -- internal reference to a consent record; never contact details
  consent_recorded_at timestamptz,
  published_on    date,
  published_precision text NOT NULL DEFAULT 'unknown' CHECK (published_precision IN ('day','month','year','unknown')),
  retrieved_on    date,
  credibility     text NOT NULL CHECK (credibility IN ('A','B','C','D')),
  licence_code    text NOT NULL REFERENCES content.licence(code),
  permitted_use   text NOT NULL DEFAULT 'cite_only' CHECK (permitted_use IN ('cite_only','reuse_with_attribution','no_use')),
  -- provenance: how Dishverse obtained or consulted the source (2.6B)
  provenance      text NOT NULL DEFAULT 'consulted_online' CHECK (provenance IN
                   ('consulted_online','library_copy','owned_copy','archive_visit','provided_by_rights_holder','interview')),
  -- research-only or non-commercial datasets are recorded so they can be refused, never relied on
  restricted_reason text,
  read_status     text NOT NULL DEFAULT 'not_read' CHECK (read_status IN ('not_read','extract_only','read_in_full')),
  replaced_by     bigint REFERENCES content.source(id),
  note            text,
  created_at      timestamptz NOT NULL DEFAULT now(),
  -- every source must be findable again: a URL, DOI, ISBN, archive reference or consented interview
  CHECK (num_nonnulls(url, doi, isbn, archive_ref, interview_ref) >= 1),
  CHECK (source_type <> 'interview' OR (interview_ref IS NOT NULL AND consent_recorded_at IS NOT NULL)),
  CHECK (published_precision = 'unknown' OR published_on IS NOT NULL),
  CHECK (source_type <> 'interview' OR provenance = 'interview'),
  CHECK (restricted_reason IS NULL OR permitted_use = 'no_use'),
  CHECK (replaced_by IS NULL OR replaced_by <> id)
);

-- ---------- places, communities, cuisines ----------
CREATE TABLE content.place (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  name          text NOT NULL,
  kind          text NOT NULL CHECK (kind IN ('country','state','province','district','city','town',
                                              'neighbourhood','historical_region','historical_polity','culinary_area')),
  is_historical boolean NOT NULL DEFAULT false,
  valid_from_year smallint,
  valid_to_year smallint,
  lat           numeric(8,5) CHECK (lat BETWEEN -90 AND 90),
  lng           numeric(8,5) CHECK (lng BETWEEN -180 AND 180),
  coordinates_verified boolean NOT NULL DEFAULT false,
  wikidata_qid  text UNIQUE CHECK (wikidata_qid ~ '^Q[1-9][0-9]*$'),
  note          text,
  CHECK ((lat IS NULL) = (lng IS NULL)),
  CHECK (valid_to_year IS NULL OR valid_from_year IS NULL OR valid_to_year >= valid_from_year),
  CHECK (kind NOT IN ('historical_region','historical_polity') OR is_historical)
);
CREATE INDEX place_latlng_idx ON content.place (lat, lng) WHERE lat IS NOT NULL;

CREATE TABLE content.place_link (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  from_place_id bigint NOT NULL REFERENCES content.place(id) ON DELETE CASCADE,
  to_place_id   bigint NOT NULL REFERENCES content.place(id) ON DELETE CASCADE,
  link_type     text NOT NULL CHECK (link_type IN ('contained_in','overlaps','historically_related_to')),
  valid_from_year smallint,
  valid_to_year smallint,
  note          text,                    -- e.g. "formerly Vellore district"
  CHECK (from_place_id <> to_place_id),
  UNIQUE (from_place_id, to_place_id, link_type, valid_from_year)
);
CREATE INDEX ON content.place_link (to_place_id, link_type);

CREATE TABLE content.community (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  name          text NOT NULL,
  description   text
);

CREATE TABLE content.cuisine (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  slug          text NOT NULL UNIQUE CHECK (content.slug_ok(slug)),
  name          text NOT NULL
);

-- ---------- claims and evidence ----------
CREATE TABLE content.claim (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  claim_key     text NOT NULL UNIQUE CHECK (claim_key ~ '^C[0-9]{2,6}$'),
  statement     text NOT NULL,
  kind          text NOT NULL CHECK (kind IN ('historical','characteristic','naming','origin','relationship','other')),
  dish_id       bigint REFERENCES content.dish(id) ON DELETE RESTRICT,
  variant_id    bigint REFERENCES content.variant(id) ON DELETE RESTRICT,
  ingredient_id bigint,                  -- FK added after ingredient table exists
  place_id      bigint REFERENCES content.place(id) ON DELETE RESTRICT,
  community_id  bigint REFERENCES content.community(id) ON DELETE RESTRICT,
  -- assigned by an editor with documented evidence; never computed from source counts
  evidence_status  text NOT NULL DEFAULT 'unassessed'
                   CHECK (evidence_status IN ('unassessed','verified','single_source','disputed','unsupported')),
  historical_status text NOT NULL DEFAULT 'not_applicable'
                   CHECK (historical_status IN ('not_applicable','established','widely_held','contested','unsupported')),
  confidence    text CHECK (confidence IN ('high','medium','low')),
  rationale     text,
  assessed_by   bigint REFERENCES content.editor(id),
  assessed_at   timestamptz,
  -- explicit publication eligibility (2.6B). Set only through content.approve_claim_for_publication;
  -- reset automatically when the statement or its assessment changes.
  public_state  text NOT NULL DEFAULT 'not_public' CHECK (public_state IN ('not_public','approved')),
  public_reviewed_by bigint REFERENCES content.editor(id),
  public_reviewed_at timestamptz,
  public_review_note text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  CHECK (num_nonnulls(dish_id, variant_id, ingredient_id, place_id, community_id) >= 1),
  CHECK (evidence_status = 'unassessed' OR (rationale IS NOT NULL AND assessed_by IS NOT NULL AND assessed_at IS NOT NULL)),
  CHECK (public_state = 'not_public' OR (public_reviewed_by IS NOT NULL AND public_reviewed_at IS NOT NULL))
);
CREATE INDEX ON content.claim (dish_id);
CREATE INDEX ON content.claim (variant_id);

-- independence is judged per claim: sources that repeat one original are placed in one group
CREATE TABLE content.claim_evidence_group (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE CASCADE,
  label         text NOT NULL,           -- e.g. "Manzilat Fatima's account"
  rationale     text NOT NULL,           -- why these sources count as one
  UNIQUE (id, claim_id),
  UNIQUE (claim_id, label)
);

CREATE TABLE content.claim_evidence (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE CASCADE,
  source_id     bigint NOT NULL REFERENCES content.source(id) ON DELETE RESTRICT,
  stance        text NOT NULL CHECK (stance IN ('supports','contradicts','qualifies','repeats_legend')),
  group_id      bigint,
  locator       text,                    -- page, section or timestamp; no copied text
  paraphrase    text,                    -- editor's own words
  UNIQUE (claim_id, source_id),
  FOREIGN KEY (group_id, claim_id) REFERENCES content.claim_evidence_group(id, claim_id) ON DELETE SET NULL (group_id)
);
CREATE INDEX ON content.claim_evidence (source_id);

-- documented exceptions to the evidence rules (2.6B). Full reading of every cited source has no exception.
CREATE TABLE content.claim_evidence_exception (
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE CASCADE,
  rule_code     text NOT NULL CHECK (rule_code IN ('independent_source_count','source_credibility')),
  justification text NOT NULL CHECK (length(btrim(justification)) >= 20),
  approved_by   bigint NOT NULL REFERENCES content.editor(id),
  approved_at   timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (claim_id, rule_code)
);

-- ---------- typed culinary relationships ----------
CREATE TABLE content.culinary_relationship (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  from_dish_id    bigint REFERENCES content.dish(id) ON DELETE CASCADE,
  from_variant_id bigint REFERENCES content.variant(id) ON DELETE CASCADE,
  to_dish_id      bigint REFERENCES content.dish(id) ON DELETE CASCADE,
  to_variant_id   bigint REFERENCES content.variant(id) ON DELETE CASCADE,
  rel_type        text NOT NULL CHECK (rel_type IN ('related_to','derived_from','influenced_by',
                                                    'often_confused_with','alternative_name_of','identity_unresolved')),
  claim_id        bigint NOT NULL REFERENCES content.claim(id) ON DELETE RESTRICT,   -- every link carries its evidence
  note            text,
  CHECK (num_nonnulls(from_dish_id, from_variant_id) = 1),
  CHECK (num_nonnulls(to_dish_id, to_variant_id) = 1),
  CHECK (from_dish_id IS DISTINCT FROM to_dish_id OR from_dish_id IS NULL),
  CHECK (from_variant_id IS DISTINCT FROM to_variant_id OR from_variant_id IS NULL)
);
CREATE UNIQUE INDEX culinary_relationship_uq ON content.culinary_relationship
  (coalesce(from_dish_id,0), coalesce(from_variant_id,0), coalesce(to_dish_id,0), coalesce(to_variant_id,0), rel_type);

-- ---------- cultural and geographical associations ----------
CREATE TABLE content.culinary_association (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dish_id       bigint REFERENCES content.dish(id) ON DELETE CASCADE,
  variant_id    bigint REFERENCES content.variant(id) ON DELETE CASCADE,
  place_id      bigint REFERENCES content.place(id) ON DELETE RESTRICT,
  community_id  bigint REFERENCES content.community(id) ON DELETE RESTRICT,
  cuisine_id    bigint REFERENCES content.cuisine(id) ON DELETE RESTRICT,
  role          text NOT NULL CHECK (role IN ('origin_claim','traditional_area','popular_in','diaspora',
                                              'community_association','cuisine_membership','influenced_by')),
  claim_id      bigint NOT NULL REFERENCES content.claim(id) ON DELETE RESTRICT,
  CHECK (num_nonnulls(dish_id, variant_id) = 1),
  CHECK (num_nonnulls(place_id, community_id, cuisine_id) = 1),
  CHECK (role <> 'cuisine_membership' OR cuisine_id IS NOT NULL)
);
CREATE INDEX ON content.culinary_association (place_id);
CREATE INDEX ON content.culinary_association (community_id);
CREATE INDEX ON content.culinary_association (dish_id);
CREATE INDEX ON content.culinary_association (variant_id);
