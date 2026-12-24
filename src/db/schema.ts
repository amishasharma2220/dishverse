// Dishverse: Drizzle schema for all 51 V1 tables (approved Phase 2.6B design, drizzle-orm 0.45).
// Covers every V1 table, key, unique constraint, check, index and relationship that Drizzle can express.
// Everything Drizzle cannot express lives in custom SQL migrations (see MIGRATIONS.md):
// extensions, functions, triggers, views, the search materialized view, roles, grants,
// and one foreign key with ON DELETE SET NULL (group_id).
// The single source of truth for tables (see docs/architecture/database/MIGRATIONS.md).
import { sql } from "drizzle-orm";
import {
  pgSchema, bigint, integer, smallint, text, boolean, numeric, date, timestamp, jsonb,
  primaryKey, foreignKey, unique, uniqueIndex, index, check, type AnyPgColumn,
} from "drizzle-orm/pg-core";

export const content = pgSchema("content");
export const audit = pgSchema("audit");

// ---------- helpers ----------
const id = () => bigint("id", { mode: "number" }).primaryKey().generatedAlwaysAsIdentity();
const ref = (name: string) => bigint(name, { mode: "number" });
const tstz = (name: string) => timestamp(name, { withTimezone: true });
const created = () => tstz("created_at").notNull().defaultNow();
const slugCheck = (table: string, col = "slug") => check(`${table}_${col}_ok`, sql.raw(`content.slug_ok(${col})`));
const inList = (col: string, values: string[]) =>
  sql.raw(`${col} IN (${values.map((v) => `'${v}'`).join(", ")})`);
const LANG = "'^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'";
const SCRIPT = "'^[A-Z][a-z]{3}$'";
const PUBLICATION = ["draft", "published", "withdrawn"];
const PUBLIC_STATE = ["not_public", "approved"];

// ======================================================================
// People and vocabularies
// ======================================================================
export const editor = content.table("editor", {
  id: id(),
  displayName: text("display_name").notNull().unique(),
  createdAt: created(),
});

export const unit = content.table("unit", {
  code: text("code").primaryKey(),
  label: text("label").notNull(),
  dimension: text("dimension").notNull(),
  toBase: numeric("to_base", { precision: 14, scale: 6 }),
  baseIsEstimate: boolean("base_is_estimate").notNull().default(false),
}, (t) => [
  check("unit_code_ok", sql`${t.code} ~ '^[a-z_]+$'`),
  check("unit_dimension_ok", inList("dimension", ["mass", "volume", "count", "length", "drops"])),
  check("unit_convertible", sql`(${t.dimension} IN ('mass','volume')) = (${t.toBase} IS NOT NULL)`),
]);

export const allergen = content.table("allergen", {
  code: text("code").primaryKey(),
  label: text("label").notNull(),
  note: text("note"),
}, (t) => [check("allergen_code_ok", sql`${t.code} ~ '^[a-z_]+$'`)]);

export const preparationState = content.table("preparation_state", {
  id: id(), slug: text("slug").notNull().unique(), label: text("label").notNull(),
}, () => [slugCheck("preparation_state")]);

export const technique = content.table("technique", {
  id: id(), slug: text("slug").notNull().unique(), label: text("label").notNull(), description: text("description"),
}, () => [slugCheck("technique")]);

export const equipment = content.table("equipment", {
  id: id(), slug: text("slug").notNull().unique(), label: text("label").notNull(),
}, () => [slugCheck("equipment")]);

export const licence = content.table("licence", {
  code: text("code").primaryKey(),
  label: text("label").notNull(),
  url: text("url"),
  allowsCommercial: boolean("allows_commercial").notNull(),
  requiresAttribution: boolean("requires_attribution").notNull(),
  shareAlike: boolean("share_alike").notNull().default(false),
  allowsDerivatives: boolean("allows_derivatives").notNull(),
});

export const classificationTerm = content.table("classification_term", {
  scheme: text("scheme").notNull(),
  code: text("code").notNull(),
  label: text("label").notNull(),
}, (t) => [
  primaryKey({ columns: [t.scheme, t.code] }),
  check("classification_scheme_ok", inList("scheme", ["course", "meal"])),
  check("classification_code_ok", sql`${t.code} ~ '^[a-z_]+$'`),
]);

// ======================================================================
// Culinary identities
// ======================================================================
export const dishFamily = content.table("dish_family", {
  id: id(),
  slug: text("slug").notNull().unique(),
  name: text("name").notNull(),
  description: text("description"),
  isNeutralGrouping: boolean("is_neutral_grouping").notNull().default(false),
  publicationState: text("publication_state").notNull().default("draft"),
  createdAt: created(),
  updatedAt: tstz("updated_at").notNull().defaultNow(),
}, () => [slugCheck("dish_family"), check("dish_family_publication_ok", inList("publication_state", PUBLICATION))]);

export const dish = content.table("dish", {
  id: id(),
  slug: text("slug").notNull().unique(),
  name: text("name").notNull(),
  nameKey: text("name_key").generatedAlwaysAs(sql`content.search_key(name)`),
  summary: text("summary"),
  identityStatus: text("identity_status").notNull().default("provisional"),
  publicationState: text("publication_state").notNull().default("draft"),
  publishedAt: tstz("published_at"),
  createdAt: created(),
  updatedAt: tstz("updated_at").notNull().defaultNow(),
}, (t) => [
  slugCheck("dish"),
  uniqueIndex("dish_name_key_uq").on(t.nameKey),
  check("dish_identity_ok", inList("identity_status", ["approved", "provisional", "unresolved", "rejected"])),
  check("dish_publication_ok", inList("publication_state", PUBLICATION)),
  check("dish_published_needs_approval",
    sql`${t.publicationState} <> 'published' OR (${t.identityStatus} = 'approved' AND ${t.publishedAt} IS NOT NULL)`),
]);

export const dishClassification = content.table("dish_classification", {
  dishId: ref("dish_id").notNull().references(() => dish.id, { onDelete: "cascade" }),
  scheme: text("scheme").notNull(),
  code: text("code").notNull(),
}, (t) => [
  primaryKey({ columns: [t.dishId, t.scheme, t.code] }),
  foreignKey({ name: "dish_classification_term_fk", columns: [t.scheme, t.code], foreignColumns: [classificationTerm.scheme, classificationTerm.code] }).onDelete("restrict"),
]);

export const dishFamilyMember = content.table("dish_family_member", {
  familyId: ref("family_id").notNull().references(() => dishFamily.id, { onDelete: "restrict" }),
  dishId: ref("dish_id").notNull().references(() => dish.id, { onDelete: "restrict" }),
}, (t) => [primaryKey({ columns: [t.familyId, t.dishId] }), index("dish_family_member_dish_idx").on(t.dishId)]);

export const variant = content.table("variant", {
  id: id(),
  dishId: ref("dish_id").notNull().references(() => dish.id, { onDelete: "restrict" }),
  slug: text("slug").notNull(),
  name: text("name").notNull(),
  nameKey: text("name_key").generatedAlwaysAs(sql`content.search_key(name)`),
  summary: text("summary"),
  identityStatus: text("identity_status").notNull().default("provisional"),
  publicationState: text("publication_state").notNull().default("draft"),
  publishedAt: tstz("published_at"),
  createdAt: created(),
  updatedAt: tstz("updated_at").notNull().defaultNow(),
}, (t) => [
  slugCheck("variant"),
  unique("variant_dish_slug_uq").on(t.dishId, t.slug),
  unique("variant_dish_name_key_uq").on(t.dishId, t.nameKey),
  unique("variant_id_dish_uq").on(t.id, t.dishId),          // target of composite FKs
  check("variant_identity_ok", inList("identity_status", ["approved", "provisional", "rejected"])),
  check("variant_publication_ok", inList("publication_state", PUBLICATION)),
  check("variant_published_needs_approval",
    sql`${t.publicationState} <> 'published' OR (${t.identityStatus} = 'approved' AND ${t.publishedAt} IS NOT NULL)`),
]);

export const variantCriterion = content.table("variant_criterion", {
  variantId: ref("variant_id").notNull().references(() => variant.id, { onDelete: "cascade" }),
  criterion: smallint("criterion").notNull(),
  result: text("result").notNull(),
  rationale: text("rationale").notNull(),
  assessedBy: ref("assessed_by").references(() => editor.id),
  assessedAt: tstz("assessed_at").notNull().defaultNow(),
}, (t) => [
  primaryKey({ columns: [t.variantId, t.criterion] }),
  check("variant_criterion_range", sql`${t.criterion} BETWEEN 1 AND 4`),
  check("variant_criterion_result_ok", inList("result", ["pass", "partial", "fail", "unresolved"])),
]);

export const broaderLabel = content.table("broader_label", {
  id: id(),
  dishId: ref("dish_id").notNull().references(() => dish.id, { onDelete: "restrict" }),
  name: text("name").notNull(),
  nameKey: text("name_key").generatedAlwaysAs(sql`content.search_key(name)`),
  note: text("note"),
}, (t) => [unique("broader_label_dish_name_uq").on(t.dishId, t.nameKey)]);

export const broaderLabelMember = content.table("broader_label_member", {
  labelId: ref("label_id").notNull().references(() => broaderLabel.id, { onDelete: "cascade" }),
  variantId: ref("variant_id").notNull().references(() => variant.id, { onDelete: "restrict" }),
}, (t) => [primaryKey({ columns: [t.labelId, t.variantId] })]);

export const culinaryName = content.table("culinary_name", {
  id: id(),
  familyId: ref("family_id").references(() => dishFamily.id, { onDelete: "cascade" }),
  dishId: ref("dish_id").references(() => dish.id, { onDelete: "cascade" }),
  variantId: ref("variant_id").references(() => variant.id, { onDelete: "cascade" }),
  name: text("name").notNull(),
  nameKey: text("name_key").generatedAlwaysAs(sql`content.search_key(name)`),
  language: text("language").notNull(),
  script: text("script").notNull(),
  kind: text("kind").notNull(),
  isAmbiguous: boolean("is_ambiguous").notNull().default(false),
  ambiguityNote: text("ambiguity_note"),
}, (t) => [
  check("culinary_name_language_ok", sql.raw(`language ~ ${LANG}`)),
  check("culinary_name_script_ok", sql.raw(`script ~ ${SCRIPT}`)),
  check("culinary_name_kind_ok", inList("kind", ["alternative_name", "spelling", "translation", "transliteration", "regional_name"])),
  check("culinary_name_one_subject", sql`num_nonnulls(${t.familyId}, ${t.dishId}, ${t.variantId}) = 1`),
  check("culinary_name_ambiguity_note", sql`NOT ${t.isAmbiguous} OR ${t.ambiguityNote} IS NOT NULL`),
  uniqueIndex("culinary_name_uq").on(sql`coalesce(family_id,0)`, sql`coalesce(dish_id,0)`, sql`coalesce(variant_id,0)`, t.nameKey, t.language),
  index("culinary_name_key_idx").on(t.nameKey),
]);

// ======================================================================
// Sources, places, claims and evidence
// ======================================================================
export const source = content.table("source", {
  id: id(),
  sourceKey: text("source_key").notNull().unique(),
  sourceType: text("source_type").notNull(),
  title: text("title").notNull(),
  author: text("author"),
  publisher: text("publisher"),
  url: text("url"),
  doi: text("doi"),
  isbn: text("isbn"),
  archiveRef: text("archive_ref"),
  interviewRef: text("interview_ref"),
  consentRecordedAt: tstz("consent_recorded_at"),
  publishedOn: date("published_on"),
  publishedPrecision: text("published_precision").notNull().default("unknown"),
  retrievedOn: date("retrieved_on"),
  credibility: text("credibility").notNull(),
  licenceCode: text("licence_code").notNull().references(() => licence.code),
  permittedUse: text("permitted_use").notNull().default("cite_only"),
  readStatus: text("read_status").notNull().default("not_read"),
  provenance: text("provenance").notNull().default("consulted_online"),
  restrictedReason: text("restricted_reason"),
  replacedBy: ref("replaced_by").references((): AnyPgColumn => source.id),
  note: text("note"),
  // invented for development and tests; never usable by real content (set at creation, then fixed)
  isSynthetic: boolean("is_synthetic").notNull().default(false),
  createdAt: created(),
}, (t) => [
  check("source_key_ok", sql`${t.sourceKey} ~ '^S[0-9]{2,5}$'`),
  check("source_type_ok", inList("source_type", ["web_page", "news_article", "official_page", "book", "book_chapter",
    "journal_article", "archive_record", "interview", "wiki", "dataset", "cookbook"])),
  check("source_url_ok", sql`${t.url} IS NULL OR ${t.url} ~ '^https?://'`),
  check("source_doi_ok", sql`${t.doi} IS NULL OR ${t.doi} ~ '^10\\.[0-9]{4,9}/\\S+$'`),
  check("source_isbn_ok", sql`${t.isbn} IS NULL OR ${t.isbn} ~ '^(97[89])?[0-9]{9}[0-9X]$'`),
  check("source_precision_ok", inList("published_precision", ["day", "month", "year", "unknown"])),
  check("source_credibility_ok", inList("credibility", ["A", "B", "C", "D"])),
  check("source_permitted_use_ok", inList("permitted_use", ["cite_only", "reuse_with_attribution", "no_use"])),
  check("source_read_status_ok", inList("read_status", ["not_read", "extract_only", "read_in_full"])),
  check("source_provenance_ok", inList("provenance", ["consulted_online", "library_copy", "owned_copy", "archive_visit",
    "provided_by_rights_holder", "interview"])),
  check("source_findable", sql`num_nonnulls(${t.url}, ${t.doi}, ${t.isbn}, ${t.archiveRef}, ${t.interviewRef}) >= 1`),
  check("source_interview_consent",
    sql`${t.sourceType} <> 'interview' OR (${t.interviewRef} IS NOT NULL AND ${t.consentRecordedAt} IS NOT NULL)`),
  check("source_precision_needs_date", sql`${t.publishedPrecision} = 'unknown' OR ${t.publishedOn} IS NOT NULL`),
  check("source_interview_provenance", sql`${t.sourceType} <> 'interview' OR ${t.provenance} = 'interview'`),
  check("source_restricted_no_use", sql`${t.restrictedReason} IS NULL OR ${t.permittedUse} = 'no_use'`),
  check("source_not_self_replaced", sql`${t.replacedBy} IS NULL OR ${t.replacedBy} <> ${t.id}`),
]);

export const place = content.table("place", {
  id: id(),
  slug: text("slug").notNull().unique(),
  name: text("name").notNull(),
  kind: text("kind").notNull(),
  isHistorical: boolean("is_historical").notNull().default(false),
  validFromYear: smallint("valid_from_year"),
  validToYear: smallint("valid_to_year"),
  lat: numeric("lat", { precision: 8, scale: 5 }),
  lng: numeric("lng", { precision: 8, scale: 5 }),
  coordinatesVerified: boolean("coordinates_verified").notNull().default(false),
  wikidataQid: text("wikidata_qid").unique(),
  note: text("note"),
}, (t) => [
  slugCheck("place"),
  check("place_kind_ok", inList("kind", ["country", "state", "province", "district", "city", "town", "neighbourhood",
    "historical_region", "historical_polity", "culinary_area"])),
  check("place_lat_ok", sql`${t.lat} BETWEEN -90 AND 90`),
  check("place_lng_ok", sql`${t.lng} BETWEEN -180 AND 180`),
  check("place_qid_ok", sql`${t.wikidataQid} ~ '^Q[1-9][0-9]*$'`),
  check("place_latlng_pair", sql`(${t.lat} IS NULL) = (${t.lng} IS NULL)`),
  check("place_years_ok", sql`${t.validToYear} IS NULL OR ${t.validFromYear} IS NULL OR ${t.validToYear} >= ${t.validFromYear}`),
  check("place_historical_kind", sql`${t.kind} NOT IN ('historical_region','historical_polity') OR ${t.isHistorical}`),
  index("place_latlng_idx").on(t.lat, t.lng).where(sql`lat IS NOT NULL`),
]);

export const placeLink = content.table("place_link", {
  id: id(),
  fromPlaceId: ref("from_place_id").notNull().references(() => place.id, { onDelete: "cascade" }),
  toPlaceId: ref("to_place_id").notNull().references(() => place.id, { onDelete: "cascade" }),
  linkType: text("link_type").notNull(),
  validFromYear: smallint("valid_from_year"),
  validToYear: smallint("valid_to_year"),
  note: text("note"),
}, (t) => [
  check("place_link_type_ok", inList("link_type", ["contained_in", "overlaps", "historically_related_to"])),
  check("place_link_not_self", sql`${t.fromPlaceId} <> ${t.toPlaceId}`),
  unique("place_link_uq").on(t.fromPlaceId, t.toPlaceId, t.linkType, t.validFromYear),
  index("place_link_to_idx").on(t.toPlaceId, t.linkType),
]);

export const community = content.table("community", {
  id: id(), slug: text("slug").notNull().unique(), name: text("name").notNull(), description: text("description"),
}, () => [slugCheck("community")]);

export const cuisine = content.table("cuisine", {
  id: id(), slug: text("slug").notNull().unique(), name: text("name").notNull(),
}, () => [slugCheck("cuisine")]);

export const claim = content.table("claim", {
  id: id(),
  claimKey: text("claim_key").notNull().unique(),
  statement: text("statement").notNull(),
  kind: text("kind").notNull(),
  dishId: ref("dish_id").references(() => dish.id, { onDelete: "restrict" }),
  variantId: ref("variant_id").references(() => variant.id, { onDelete: "restrict" }),
  ingredientId: ref("ingredient_id").references((): AnyPgColumn => ingredient.id, { onDelete: "restrict" }),
  placeId: ref("place_id").references(() => place.id, { onDelete: "restrict" }),
  communityId: ref("community_id").references(() => community.id, { onDelete: "restrict" }),
  evidenceStatus: text("evidence_status").notNull().default("unassessed"),
  historicalStatus: text("historical_status").notNull().default("not_applicable"),
  confidence: text("confidence"),
  rationale: text("rationale"),
  assessedBy: ref("assessed_by").references(() => editor.id),
  assessedAt: tstz("assessed_at"),
  publicState: text("public_state").notNull().default("not_public"),
  publicReviewedBy: ref("public_reviewed_by").references(() => editor.id),
  publicReviewedAt: tstz("public_reviewed_at"),
  publicReviewNote: text("public_review_note"),
  isSynthetic: boolean("is_synthetic").notNull().default(false),
  createdAt: created(),
}, (t) => [
  check("claim_key_ok", sql`${t.claimKey} ~ '^C[0-9]{2,6}$'`),
  check("claim_kind_ok", inList("kind", ["historical", "characteristic", "naming", "origin", "relationship", "other"])),
  check("claim_evidence_status_ok", inList("evidence_status", ["unassessed", "verified", "single_source", "disputed", "unsupported"])),
  check("claim_historical_status_ok", inList("historical_status", ["not_applicable", "established", "widely_held", "contested", "unsupported"])),
  check("claim_confidence_ok", inList("confidence", ["high", "medium", "low"])),
  check("claim_public_state_ok", inList("public_state", PUBLIC_STATE)),
  check("claim_has_subject", sql`num_nonnulls(${t.dishId}, ${t.variantId}, ${t.ingredientId}, ${t.placeId}, ${t.communityId}) >= 1`),
  check("claim_assessment_documented", sql`${t.evidenceStatus} = 'unassessed' OR (${t.rationale} IS NOT NULL AND ${t.assessedBy} IS NOT NULL AND ${t.assessedAt} IS NOT NULL)`),
  check("claim_public_reviewed", sql`${t.publicState} = 'not_public' OR (${t.publicReviewedBy} IS NOT NULL AND ${t.publicReviewedAt} IS NOT NULL)`),
  index("claim_dish_idx").on(t.dishId),
  index("claim_variant_idx").on(t.variantId),
]);

export const claimEvidenceGroup = content.table("claim_evidence_group", {
  id: id(),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "cascade" }),
  label: text("label").notNull(),
  rationale: text("rationale").notNull(),
}, (t) => [unique("claim_evidence_group_id_claim_uq").on(t.id, t.claimId), unique("claim_evidence_group_label_uq").on(t.claimId, t.label)]);

export const claimEvidence = content.table("claim_evidence", {
  id: id(),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "cascade" }),
  sourceId: ref("source_id").notNull().references(() => source.id, { onDelete: "restrict" }),
  stance: text("stance").notNull(),
  groupId: ref("group_id"),   // composite FK with ON DELETE SET NULL (group_id): custom SQL migration
  locator: text("locator"),
  paraphrase: text("paraphrase"),
}, (t) => [
  check("claim_evidence_stance_ok", inList("stance", ["supports", "contradicts", "qualifies", "repeats_legend"])),
  unique("claim_evidence_uq").on(t.claimId, t.sourceId),
  index("claim_evidence_source_idx").on(t.sourceId),
]);

export const claimEvidenceException = content.table("claim_evidence_exception", {
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "cascade" }),
  ruleCode: text("rule_code").notNull(),
  justification: text("justification").notNull(),
  approvedBy: ref("approved_by").notNull().references(() => editor.id),
  approvedAt: tstz("approved_at").notNull().defaultNow(),
}, (t) => [
  primaryKey({ columns: [t.claimId, t.ruleCode] }),
  check("claim_evidence_exception_rule_ok", inList("rule_code", ["independent_source_count", "source_credibility"])),
  check("claim_evidence_exception_justified", sql`length(btrim(${t.justification})) >= 20`),
]);

export const culinaryRelationship = content.table("culinary_relationship", {
  id: id(),
  fromDishId: ref("from_dish_id").references(() => dish.id, { onDelete: "cascade" }),
  fromVariantId: ref("from_variant_id").references(() => variant.id, { onDelete: "cascade" }),
  toDishId: ref("to_dish_id").references(() => dish.id, { onDelete: "cascade" }),
  toVariantId: ref("to_variant_id").references(() => variant.id, { onDelete: "cascade" }),
  relType: text("rel_type").notNull(),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "restrict" }),
  note: text("note"),
}, (t) => [
  check("culinary_relationship_type_ok", inList("rel_type", ["related_to", "derived_from", "influenced_by", "often_confused_with",
    "alternative_name_of", "identity_unresolved"])),
  check("culinary_relationship_one_from", sql`num_nonnulls(${t.fromDishId}, ${t.fromVariantId}) = 1`),
  check("culinary_relationship_one_to", sql`num_nonnulls(${t.toDishId}, ${t.toVariantId}) = 1`),
  check("culinary_relationship_not_self_dish", sql`${t.fromDishId} IS DISTINCT FROM ${t.toDishId} OR ${t.fromDishId} IS NULL`),
  check("culinary_relationship_not_self_variant", sql`${t.fromVariantId} IS DISTINCT FROM ${t.toVariantId} OR ${t.fromVariantId} IS NULL`),
  uniqueIndex("culinary_relationship_uq").on(sql`coalesce(from_dish_id,0)`, sql`coalesce(from_variant_id,0)`,
    sql`coalesce(to_dish_id,0)`, sql`coalesce(to_variant_id,0)`, t.relType),
]);

export const culinaryAssociation = content.table("culinary_association", {
  id: id(),
  dishId: ref("dish_id").references(() => dish.id, { onDelete: "cascade" }),
  variantId: ref("variant_id").references(() => variant.id, { onDelete: "cascade" }),
  placeId: ref("place_id").references(() => place.id, { onDelete: "restrict" }),
  communityId: ref("community_id").references(() => community.id, { onDelete: "restrict" }),
  cuisineId: ref("cuisine_id").references(() => cuisine.id, { onDelete: "restrict" }),
  role: text("role").notNull(),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "restrict" }),
}, (t) => [
  check("culinary_association_role_ok", inList("role", ["origin_claim", "traditional_area", "popular_in", "diaspora",
    "community_association", "cuisine_membership", "influenced_by"])),
  check("culinary_association_one_subject", sql`num_nonnulls(${t.dishId}, ${t.variantId}) = 1`),
  check("culinary_association_one_target", sql`num_nonnulls(${t.placeId}, ${t.communityId}, ${t.cuisineId}) = 1`),
  check("culinary_association_cuisine_role", sql`${t.role} <> 'cuisine_membership' OR ${t.cuisineId} IS NOT NULL`),
  index("culinary_association_place_idx").on(t.placeId),
  index("culinary_association_community_idx").on(t.communityId),
  index("culinary_association_dish_idx").on(t.dishId),
  index("culinary_association_variant_idx").on(t.variantId),
]);

// ======================================================================
// Ingredients
// ======================================================================
export const ingredient = content.table("ingredient", {
  id: id(),
  slug: text("slug").notNull().unique(),
  canonicalName: text("canonical_name").notNull(),
  kind: text("kind").notNull().default("single"),
  compositionDeclared: boolean("composition_declared").notNull().default(false),
  animalOrigin: text("animal_origin").notNull().default("unknown"),
  allergenProfile: text("allergen_profile").notNull().default("incomplete"),
  description: text("description"),
}, (t) => [
  slugCheck("ingredient"),
  check("ingredient_kind_ok", inList("kind", ["single", "composite", "bundle"])),
  check("ingredient_animal_origin_ok", inList("animal_origin", ["none", "meat", "fish_seafood", "egg", "dairy", "honey", "unknown"])),
  check("ingredient_allergen_profile_ok", inList("allergen_profile", ["complete", "incomplete"])),
  check("ingredient_single_not_declared", sql`${t.kind} <> 'single' OR NOT ${t.compositionDeclared}`),
  check("ingredient_undeclared_composite_incomplete",
    sql`NOT (${t.kind} = 'composite' AND NOT ${t.compositionDeclared} AND ${t.allergenProfile} = 'complete')`),
]);

export const ingredientForm = content.table("ingredient_form", {
  id: id(),
  ingredientId: ref("ingredient_id").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  slug: text("slug").notNull(),
  label: text("label").notNull(),
}, (t) => [
  slugCheck("ingredient_form"),
  unique("ingredient_form_slug_uq").on(t.ingredientId, t.slug),
  unique("ingredient_form_id_ingredient_uq").on(t.id, t.ingredientId),
]);

export const ingredientAlias = content.table("ingredient_alias", {
  id: id(),
  ingredientId: ref("ingredient_id").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  formId: ref("form_id"),
  alias: text("alias").notNull(),
  aliasKey: text("alias_key").generatedAlwaysAs(sql`content.search_key(alias)`),
  language: text("language").notNull(),
  script: text("script").notNull(),
  region: text("region"),
  isAmbiguous: boolean("is_ambiguous").notNull().default(false),
  ambiguityNote: text("ambiguity_note"),
}, (t) => [
  foreignKey({ name: "ingredient_alias_form_fk", columns: [t.formId, t.ingredientId], foreignColumns: [ingredientForm.id, ingredientForm.ingredientId] }),
  check("ingredient_alias_language_ok", sql.raw(`language ~ ${LANG}`)),
  check("ingredient_alias_script_ok", sql.raw(`script ~ ${SCRIPT}`)),
  check("ingredient_alias_ambiguity_note", sql`NOT ${t.isAmbiguous} OR ${t.ambiguityNote} IS NOT NULL`),
  unique("ingredient_alias_uq").on(t.ingredientId, t.aliasKey, t.language),
  index("ingredient_alias_key_idx").on(t.aliasKey),
]);

export const ingredientRelation = content.table("ingredient_relation", {
  ingredientA: ref("ingredient_a").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  ingredientB: ref("ingredient_b").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  relation: text("relation").notNull(),
  note: text("note").notNull(),
}, (t) => [
  primaryKey({ columns: [t.ingredientA, t.ingredientB, t.relation] }),
  check("ingredient_relation_type_ok", inList("relation", ["related", "commonly_confused"])),
  check("ingredient_relation_ordered", sql`${t.ingredientA} < ${t.ingredientB}`),
]);

export const ingredientComponent = content.table("ingredient_component", {
  compositeId: ref("composite_id").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  componentId: ref("component_id").notNull().references(() => ingredient.id, { onDelete: "restrict" }),
}, (t) => [
  primaryKey({ columns: [t.compositeId, t.componentId] }),
  check("ingredient_component_not_self", sql`${t.compositeId} <> ${t.componentId}`),
]);

export const ingredientAllergen = content.table("ingredient_allergen", {
  id: id(),
  ingredientId: ref("ingredient_id").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  formId: ref("form_id"),
  allergenCode: text("allergen_code").notNull().references(() => allergen.code),
  status: text("status").notNull(),
  basis: text("basis").notNull(),
}, (t) => [
  foreignKey({ name: "ingredient_allergen_form_fk", columns: [t.formId, t.ingredientId], foreignColumns: [ingredientForm.id, ingredientForm.ingredientId] }).onDelete("cascade"),
  check("ingredient_allergen_status_ok", inList("status", ["contains", "may_contain"])),
  uniqueIndex("ingredient_allergen_uq").on(t.ingredientId, sql`coalesce(form_id,0)`, t.allergenCode),
]);

export const ingredientUnitConversion = content.table("ingredient_unit_conversion", {
  id: id(),
  ingredientId: ref("ingredient_id").notNull().references(() => ingredient.id, { onDelete: "cascade" }),
  formId: ref("form_id"),
  unitCode: text("unit_code").notNull().references(() => unit.code),
  gramsPerUnit: numeric("grams_per_unit", { precision: 12, scale: 4 }).notNull(),
  isEstimate: boolean("is_estimate").notNull().default(true),
  basis: text("basis").notNull(),
  sourceId: ref("source_id").references(() => source.id, { onDelete: "restrict" }),
}, (t) => [
  foreignKey({ name: "ingredient_unit_conversion_form_fk", columns: [t.formId, t.ingredientId], foreignColumns: [ingredientForm.id, ingredientForm.ingredientId] }).onDelete("cascade"),
  check("ingredient_unit_conversion_positive", sql`${t.gramsPerUnit} > 0`),
  uniqueIndex("ingredient_unit_conversion_uq").on(t.ingredientId, sql`coalesce(form_id,0)`, t.unitCode),
]);

export const variantCharacteristic = content.table("variant_characteristic", {
  id: id(),
  variantId: ref("variant_id").notNull().references(() => variant.id, { onDelete: "cascade" }),
  aspect: text("aspect").notNull(),
  ingredientId: ref("ingredient_id").references(() => ingredient.id, { onDelete: "restrict" }),
  valueText: text("value_text").notNull(),
  typicality: text("typicality").notNull(),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "restrict" }),
  publicState: text("public_state").notNull().default("not_public"),
  publicReviewedBy: ref("public_reviewed_by").references(() => editor.id),
  publicReviewedAt: tstz("public_reviewed_at"),
}, (t) => [
  check("variant_characteristic_aspect_ok", inList("aspect", ["rice", "protein", "method", "cooking_liquid", "distinctive_addition",
    "heat_level", "fat", "tomato", "accompaniment", "occasion", "texture", "other"])),
  check("variant_characteristic_typicality_ok", inList("typicality", ["typical", "common_alternative", "optional", "disputed"])),
  check("variant_characteristic_public_state_ok", inList("public_state", PUBLIC_STATE)),
  check("variant_characteristic_public_reviewed",
    sql`${t.publicState} = 'not_public' OR (${t.publicReviewedBy} IS NOT NULL AND ${t.publicReviewedAt} IS NOT NULL)`),
  index("variant_characteristic_variant_aspect_idx").on(t.variantId, t.aspect),
]);

// ======================================================================
// Recipes and versions
// ======================================================================
export const recipe = content.table("recipe", {
  id: id(),
  slug: text("slug").notNull().unique(),
  dishId: ref("dish_id").notNull().references(() => dish.id, { onDelete: "restrict" }),
  variantId: ref("variant_id"),
  isSynthetic: boolean("is_synthetic").notNull().default(false),
  createdAt: created(),
}, (t) => [
  slugCheck("recipe"),
  // an optional variant, which must belong to the recipe's dish
  foreignKey({ name: "recipe_variant_of_dish_fk", columns: [t.variantId, t.dishId], foreignColumns: [variant.id, variant.dishId] }).onDelete("restrict"),
  unique("recipe_id_dish_uq").on(t.id, t.dishId),
  index("recipe_dish_idx").on(t.dishId),
  index("recipe_variant_idx").on(t.variantId),
]);

export const recipeVersion = content.table("recipe_version", {
  id: id(),
  recipeId: ref("recipe_id").notNull().references(() => recipe.id, { onDelete: "restrict" }),
  versionNo: integer("version_no").notNull(),
  basedOnVersionId: ref("based_on_version_id").references((): AnyPgColumn => recipeVersion.id),
  title: text("title").notNull(),
  intro: text("intro"),
  yieldServings: smallint("yield_servings"),
  activeMin: smallint("active_min"),
  cookingMin: smallint("cooking_min"),
  restingMin: smallint("resting_min"),
  marinatingMin: integer("marinating_min"),
  totalMin: integer("total_min"),
  stepsOverlapNote: text("steps_overlap_note"),
  difficulty: text("difficulty"),
  scaleMin: numeric("scale_min", { precision: 4, scale: 2 }),
  scaleMax: numeric("scale_max", { precision: 4, scale: 2 }),
  scaleNote: text("scale_note"),
  foodSafetyNote: text("food_safety_note"),
  changeSummary: text("change_summary"),
  lockedAt: tstz("locked_at"),
  lockedBy: ref("locked_by").references(() => editor.id),
  createdAt: created(),
}, (t) => [
  check("recipe_version_no_ok", sql`${t.versionNo} >= 1`),
  check("recipe_version_yield_ok", sql`${t.yieldServings} > 0`),
  check("recipe_version_active_ok", sql`${t.activeMin} >= 0`),
  check("recipe_version_cooking_ok", sql`${t.cookingMin} >= 0`),
  check("recipe_version_resting_ok", sql`${t.restingMin} >= 0`),
  check("recipe_version_marinating_ok", sql`${t.marinatingMin} >= 0`),
  check("recipe_version_total_ok", sql`${t.totalMin} >= 0`),
  check("recipe_version_difficulty_ok", inList("difficulty", ["easy", "medium", "hard"])),
  check("recipe_version_scale_min_ok", sql`${t.scaleMin} > 0`),
  check("recipe_version_scale_range", sql`${t.scaleMax} IS NULL OR ${t.scaleMin} IS NULL OR ${t.scaleMax} >= ${t.scaleMin}`),
  check("recipe_version_lock_attributed", sql`${t.lockedAt} IS NULL OR ${t.lockedBy} IS NOT NULL`),
  check("recipe_version_change_summary", sql`${t.basedOnVersionId} IS NULL OR ${t.changeSummary} IS NOT NULL`),
  unique("recipe_version_no_uq").on(t.recipeId, t.versionNo),
  unique("recipe_version_id_recipe_uq").on(t.id, t.recipeId),
]);

export const ingredientGroup = content.table("ingredient_group", {
  id: id(),
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "cascade" }),
  position: smallint("position").notNull(),
  name: text("name").notNull(),
}, (t) => [
  check("ingredient_group_position_ok", sql`${t.position} >= 1`),
  unique("ingredient_group_position_uq").on(t.versionId, t.position),
  unique("ingredient_group_id_version_uq").on(t.id, t.versionId),
]);

export const recipeIngredient = content.table("recipe_ingredient", {
  id: id(),
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "cascade" }),
  groupId: ref("group_id").notNull(),
  position: smallint("position").notNull(),
  ingredientId: ref("ingredient_id").notNull().references(() => ingredient.id, { onDelete: "restrict" }),
  formId: ref("form_id"),
  prepStateId: ref("prep_state_id").references(() => preparationState.id),
  prepDetail: text("prep_detail"),
  quantityMin: numeric("quantity_min", { precision: 12, scale: 4 }),   // exact decimals; read as strings by node-postgres
  quantityMax: numeric("quantity_max", { precision: 12, scale: 4 }),
  unitCode: text("unit_code").references(() => unit.code),
  qualitativeAmount: text("qualitative_amount"),
  isOptional: boolean("is_optional").notNull().default(false),
  alternativeSet: smallint("alternative_set"),
  lineRole: text("line_role").notNull().default("eaten"),
  note: text("note"),
}, (t) => [
  foreignKey({ name: "recipe_ingredient_group_fk", columns: [t.groupId, t.versionId], foreignColumns: [ingredientGroup.id, ingredientGroup.versionId] }).onDelete("cascade"),
  foreignKey({ name: "recipe_ingredient_form_fk", columns: [t.formId, t.ingredientId], foreignColumns: [ingredientForm.id, ingredientForm.ingredientId] }),
  unique("recipe_ingredient_position_uq").on(t.groupId, t.position),
  check("recipe_ingredient_position_ok", sql`${t.position} >= 1`),
  check("recipe_ingredient_quantity_ok", sql`${t.quantityMin} > 0`),
  check("recipe_ingredient_qualitative_ok", inList("qualitative_amount", ["to_taste", "as_needed", "for_frying", "for_garnish"])),
  check("recipe_ingredient_alternative_ok", sql`${t.alternativeSet} >= 1`),
  check("recipe_ingredient_role_ok", inList("line_role", ["eaten", "not_eaten_contact"])),
  check("recipe_ingredient_range", sql`${t.quantityMax} IS NULL OR (${t.quantityMin} IS NOT NULL AND ${t.quantityMax} >= ${t.quantityMin})`),
  check("recipe_ingredient_unit_pair", sql`(${t.quantityMin} IS NULL) = (${t.unitCode} IS NULL)`),
  check("recipe_ingredient_has_amount", sql`${t.quantityMin} IS NOT NULL OR ${t.qualitativeAmount} IS NOT NULL OR ${t.isOptional}`),
  index("recipe_ingredient_version_idx").on(t.versionId),
  index("recipe_ingredient_ingredient_idx").on(t.ingredientId),
]);

export const recipeStep = content.table("recipe_step", {
  id: id(),
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "cascade" }),
  position: smallint("position").notNull(),
  instruction: text("instruction").notNull(),
  timerSeconds: integer("timer_seconds"),
  timerLabel: text("timer_label"),
  targetTempC: numeric("target_temp_c", { precision: 5, scale: 1 }),
}, (t) => [
  check("recipe_step_position_ok", sql`${t.position} >= 1`),
  check("recipe_step_timer_ok", sql`${t.timerSeconds} > 0`),
  check("recipe_step_timer_label", sql`${t.timerSeconds} IS NULL OR ${t.timerLabel} IS NOT NULL`),
  unique("recipe_step_position_uq").on(t.versionId, t.position),
]);

export const recipeStepTechnique = content.table("recipe_step_technique", {
  stepId: ref("step_id").notNull().references(() => recipeStep.id, { onDelete: "cascade" }),
  techniqueId: ref("technique_id").notNull().references(() => technique.id, { onDelete: "restrict" }),
}, (t) => [primaryKey({ columns: [t.stepId, t.techniqueId] })]);

export const recipeVersionEquipment = content.table("recipe_version_equipment", {
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "cascade" }),
  equipmentId: ref("equipment_id").notNull().references(() => equipment.id, { onDelete: "restrict" }),
  note: text("note"),
}, (t) => [primaryKey({ columns: [t.versionId, t.equipmentId] })]);

export const recipeVersionClaim = content.table("recipe_version_claim", {
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "cascade" }),
  claimId: ref("claim_id").notNull().references(() => claim.id, { onDelete: "restrict" }),
  reliance: text("reliance").notNull(),
}, (t) => [
  primaryKey({ columns: [t.versionId, t.claimId] }),
  check("recipe_version_claim_reliance_ok", inList("reliance", ["characteristic", "optional_feature"])),
]);

// ======================================================================
// Deployment environment (one row, written only by the database owner)
// ======================================================================
// Synthetic content may be published only where this says development or test. With no row the
// database counts as production. Once production, it cannot be changed back (custom migration).
export const deploymentEnvironment = content.table("deployment_environment", {
  singleton: boolean("singleton").primaryKey().default(true),
  environment: text("environment").notNull(),
  setAt: tstz("set_at").notNull().defaultNow(),
  note: text("note"),
}, (t) => [
  check("deployment_environment_singleton", sql`${t.singleton}`),
  check("deployment_environment_ok", inList("environment", ["development", "test", "production"])),
]);

// ======================================================================
// Verification, cultural review, media, publication, audit
// ======================================================================
export const verificationEvent = content.table("verification_event", {
  id: id(),
  versionId: ref("version_id").notNull().references(() => recipeVersion.id, { onDelete: "restrict" }),
  step: text("step").notNull(),
  outcome: text("outcome").notNull(),
  performedBy: ref("performed_by").references(() => editor.id),
  performedAt: tstz("performed_at").notNull().defaultNow(),
  isAutomatic: boolean("is_automatic").notNull().default(false),
  isSelfReview: boolean("is_self_review").notNull().default(false),
  checklist: jsonb("checklist"),
  kitchenLog: jsonb("kitchen_log"),
  note: text("note").notNull(),
}, (t) => [
  check("verification_event_step_ok", inList("step", ["source_verified", "editorial_reviewed", "kitchen_tested"])),
  check("verification_event_outcome_ok", inList("outcome", ["passed", "failed", "revoked"])),
  // the two functions are created by the custom SQL migration that precedes this table
  check("verification_event_kitchen_log_complete",
    sql`${t.step} <> 'kitchen_tested' OR ${t.outcome} <> 'passed' OR content.kitchen_log_complete(${t.kitchenLog})`),
  check("verification_event_checklist_complete",
    sql`${t.step} <> 'editorial_reviewed' OR ${t.outcome} <> 'passed' OR content.checklist_complete(${t.checklist})`),
  check("verification_event_note_ok", sql`length(btrim(${t.note})) >= 5`),
  // an editor records every event except the automatic revocation that follows an evidence change
  check("verification_event_actor_ok", sql`CASE WHEN ${t.isAutomatic} THEN ${t.performedBy} IS NULL AND ${t.outcome} = 'revoked' ELSE ${t.performedBy} IS NOT NULL END`),
  index("verification_event_version_idx").on(t.versionId, t.step, t.performedAt.desc().nullsFirst()),
]);

export const culturalReview = content.table("cultural_review", {
  id: id(),
  variantId: ref("variant_id").references(() => variant.id, { onDelete: "restrict" }),
  versionId: ref("version_id").references(() => recipeVersion.id, { onDelete: "restrict" }),
  reviewerName: text("reviewer_name").notNull(),
  relationshipToCuisine: text("relationship_to_cuisine").notNull(),
  reviewLevel: text("review_level").notNull(),
  consentToCredit: boolean("consent_to_credit").notNull(),
  consentRecordedAt: tstz("consent_recorded_at").notNull(),
  reviewedOn: date("reviewed_on").notNull(),
  outcome: text("outcome").notNull(),
  notes: text("notes"),
}, (t) => [
  check("cultural_review_level_ok", inList("review_level", ["community_member", "subject_expert"])),
  check("cultural_review_outcome_ok", inList("outcome", ["endorsed", "endorsed_with_changes", "not_endorsed"])),
  check("cultural_review_one_subject", sql`num_nonnulls(${t.variantId}, ${t.versionId}) = 1`),
]);

export const mediaAsset = content.table("media_asset", {
  id: id(),
  storageKey: text("storage_key").unique(),
  sourceUrl: text("source_url"),
  creator: text("creator").notNull(),
  licenceCode: text("licence_code").notNull().references(() => licence.code),
  attributionText: text("attribution_text").notNull(),
  capturedOn: date("captured_on"),
  retrievedOn: date("retrieved_on"),
  depicts: text("depicts").notNull(),
  isAiGenerated: boolean("is_ai_generated").notNull().default(false),
  recipeVersionId: ref("recipe_version_id").references(() => recipeVersion.id, { onDelete: "restrict" }),
  rightsCheck: text("rights_check").notNull().default("pending"),
  flags: text("flags").array().notNull().default(sql`'{}'`),
  editNote: text("edit_note"),
  isEdited: boolean("is_edited").notNull().default(false),
  aiDisclosure: text("ai_disclosure"),
  publicState: text("public_state").notNull().default("not_public"),
  publicReviewedBy: ref("public_reviewed_by").references(() => editor.id),
  publicReviewedAt: tstz("public_reviewed_at"),
}, (t) => [
  check("media_asset_source_url_ok", sql`${t.sourceUrl} IS NULL OR ${t.sourceUrl} ~ '^https?://'`),
  check("media_asset_depicts_ok", inList("depicts", ["documentary_dish", "recipe_result", "illustration", "place", "ingredient"])),
  check("media_asset_rights_ok", inList("rights_check", ["pending", "cleared", "rejected"])),
  check("media_asset_flags_ok", sql`${t.flags} <@ ARRAY['branding','identifiable_person','authorship_doubt','low_resolution']::text[]`),
  check("media_asset_public_state_ok", inList("public_state", PUBLIC_STATE)),
  check("media_asset_ai_illustration_only", sql`NOT ${t.isAiGenerated} OR ${t.depicts} = 'illustration'`),
  check("media_asset_ai_disclosed", sql`NOT ${t.isAiGenerated} OR ${t.aiDisclosure} IS NOT NULL`),
  check("media_asset_edit_noted", sql`NOT ${t.isEdited} OR ${t.editNote} IS NOT NULL`),
  check("media_asset_public_reviewed", sql`${t.publicState} = 'not_public' OR (${t.publicReviewedBy} IS NOT NULL AND ${t.publicReviewedAt} IS NOT NULL)`),
  check("media_asset_result_has_version", sql`(${t.depicts} = 'recipe_result') = (${t.recipeVersionId} IS NOT NULL)`),
]);

export const mediaLink = content.table("media_link", {
  mediaId: ref("media_id").notNull().references(() => mediaAsset.id, { onDelete: "cascade" }),
  dishId: ref("dish_id").references(() => dish.id, { onDelete: "cascade" }),
  variantId: ref("variant_id").references(() => variant.id, { onDelete: "cascade" }),
  recipeId: ref("recipe_id").references(() => recipe.id, { onDelete: "cascade" }),
  role: text("role").notNull(),
  position: smallint("position").notNull().default(1),
  caption: text("caption").notNull(),
}, (t) => [
  check("media_link_role_ok", inList("role", ["hero", "gallery", "inline"])),
  check("media_link_one_target", sql`num_nonnulls(${t.dishId}, ${t.variantId}, ${t.recipeId}) = 1`),
  uniqueIndex("media_link_uq").on(t.mediaId, sql`coalesce(dish_id,0)`, sql`coalesce(variant_id,0)`, sql`coalesce(recipe_id,0)`),
]);

export const recipePublication = content.table("recipe_publication", {
  recipeId: ref("recipe_id").primaryKey().references(() => recipe.id, { onDelete: "restrict" }),
  versionId: ref("version_id").notNull(),
  publishedAt: tstz("published_at").notNull().defaultNow(),
  publishedBy: ref("published_by").notNull().references(() => editor.id),
}, (t) => [
  foreignKey({ name: "recipe_publication_version_fk", columns: [t.versionId, t.recipeId], foreignColumns: [recipeVersion.id, recipeVersion.recipeId] }),
]);

export const publicationEvent = audit.table("publication_event", {
  id: id(),
  entity: text("entity").notNull(),
  entityId: ref("entity_id").notNull(),
  action: text("action").notNull(),
  versionId: ref("version_id"),
  previousVersionId: ref("previous_version_id"),
  reason: text("reason").notNull(),
  performedBy: ref("performed_by").references(() => editor.id),
  performedAt: tstz("performed_at").notNull().defaultNow(),
  isAutomatic: boolean("is_automatic").notNull().default(false),
}, (t) => [
  check("publication_event_actor_ok", sql`${t.isAutomatic} OR ${t.performedBy} IS NOT NULL`),
  check("publication_event_entity_ok", inList("entity", ["dish", "variant", "recipe", "dish_family", "claim", "characteristic", "media"])),
  check("publication_event_action_ok", inList("action", ["publish", "replace", "withdraw", "approve", "unapprove", "auto_withdraw"])),
]);

export const changeLog = audit.table("change_log", {
  id: id(),
  tableName: text("table_name").notNull(),
  rowId: ref("row_id"),
  action: text("action").notNull(),
  changedBy: text("changed_by").notNull().default(sql`CURRENT_USER`),
  editorId: ref("editor_id"),
  reason: text("reason"),
  oldRow: jsonb("old_row"),
  newRow: jsonb("new_row"),
  changedAt: tstz("changed_at").notNull().defaultNow(),
}, (t) => [
  check("change_log_action_ok", inList("action", ["INSERT", "UPDATE", "DELETE", "CORRECTION"])),
  index("change_log_row_idx").on(t.tableName, t.rowId, t.changedAt.desc().nullsFirst()),
]);
