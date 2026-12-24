# Entity relationship diagram

Status: Phase 2.6B development baseline, approved 23 December 2026, plus the Phase 2.7 deployment_environment
setting (24 December 2026). 52 tables in two schemas
(`content` for editorial data, `audit` for history). The website reads only the `pub` views,
which are not drawn here.

## Domains at a glance

| Domain | Tables | Key relationships |
|---|---|---|
| Culinary identity | dish_family, dish_family_member, dish, dish_classification, classification_term, variant, variant_criterion, broader_label, broader_label_member, culinary_name, culinary_relationship, variant_characteristic | dish 1:n variant; variant 1:4 variant_criterion; dish n:m course and meal terms; every relationship and characteristic n:1 claim |
| Places, communities, cuisines | place, place_link, community, cuisine, culinary_association | place n:m place (contained in, overlaps, historically related); dish or variant n:m place, community or cuisine through culinary_association |
| Sources, claims, evidence | source, licence, claim, claim_evidence, claim_evidence_group, claim_evidence_exception | claim n:m source with a stance; independence grouped per claim; documented exceptions per claim |
| Ingredients | ingredient, ingredient_form, ingredient_alias, ingredient_relation, ingredient_component, ingredient_allergen, ingredient_unit_conversion, allergen, unit, preparation_state | ingredient 1:n form and alias; composite n:m component (no cycles); allergens per ingredient or form; conversions per ingredient, form and unit |
| Recipes and immutable versions | recipe, recipe_version, ingredient_group, recipe_ingredient, recipe_step, recipe_step_technique, technique, recipe_version_equipment, equipment, recipe_version_claim | a recipe's optional variant must belong to its dish; recipe 1:n version; a locked version and its child rows never change |
| Review, media, publication, audit | editor, deployment_environment (one row), verification_event, cultural_review, media_asset, media_link, recipe_publication, audit.publication_event, audit.change_log | version 1:n verification_event (append-only); recipe 1:0..1 recipe_publication pointing at one version |

## Complete diagram

<!-- generated from the database catalog: 52 tables, 93 foreign keys -->
Regenerate it from a test database built by `npm run db:test` (the real migrations) whenever the schema changes; never edit it by hand.
Notation: `||` exactly one, `|o` zero or one, `o{` zero or more. Primary and foreign keys are marked PK and FK.

```mermaid
erDiagram
  audit_change_log {
    bigint id PK
    text table_name
    bigint row_id
    text action
    text changed_by
    bigint editor_id
    text reason
    jsonb old_row
    jsonb new_row
    timestamp_with_time_zone changed_at
  }
  audit_publication_event {
    bigint id PK
    text entity
    bigint entity_id
    text action
    bigint version_id
    bigint previous_version_id
    text reason
    bigint performed_by FK
    timestamp_with_time_zone performed_at
    boolean is_automatic
  }
  allergen {
    text code PK
    text label
    text note
  }
  broader_label {
    bigint id PK
    bigint dish_id FK
    text name
    text name_key
    text note
  }
  broader_label_member {
    bigint label_id PK,FK
    bigint variant_id PK,FK
  }
  claim {
    bigint id PK
    text claim_key
    text statement
    text kind
    bigint dish_id FK
    bigint variant_id FK
    bigint ingredient_id FK
    bigint place_id FK
    bigint community_id FK
    text evidence_status
    text historical_status
    text confidence
    text rationale
    bigint assessed_by FK
    timestamp_with_time_zone assessed_at
    text public_state
    bigint public_reviewed_by FK
    timestamp_with_time_zone public_reviewed_at
    text public_review_note
    timestamp_with_time_zone created_at
    boolean is_synthetic
  }
  claim_evidence {
    bigint id PK
    bigint claim_id FK
    bigint source_id FK
    text stance
    bigint group_id FK
    text locator
    text paraphrase
  }
  claim_evidence_exception {
    bigint claim_id PK,FK
    text rule_code PK
    text justification
    bigint approved_by FK
    timestamp_with_time_zone approved_at
  }
  claim_evidence_group {
    bigint id PK
    bigint claim_id FK
    text label
    text rationale
  }
  classification_term {
    text scheme PK
    text code PK
    text label
  }
  community {
    bigint id PK
    text slug
    text name
    text description
  }
  cuisine {
    bigint id PK
    text slug
    text name
  }
  culinary_association {
    bigint id PK
    bigint dish_id FK
    bigint variant_id FK
    bigint place_id FK
    bigint community_id FK
    bigint cuisine_id FK
    text role
    bigint claim_id FK
  }
  culinary_name {
    bigint id PK
    bigint family_id FK
    bigint dish_id FK
    bigint variant_id FK
    text name
    text name_key
    text language
    text script
    text kind
    boolean is_ambiguous
    text ambiguity_note
  }
  culinary_relationship {
    bigint id PK
    bigint from_dish_id FK
    bigint from_variant_id FK
    bigint to_dish_id FK
    bigint to_variant_id FK
    text rel_type
    bigint claim_id FK
    text note
  }
  cultural_review {
    bigint id PK
    bigint variant_id FK
    bigint version_id FK
    text reviewer_name
    text relationship_to_cuisine
    text review_level
    boolean consent_to_credit
    timestamp_with_time_zone consent_recorded_at
    date reviewed_on
    text outcome
    text notes
  }
  deployment_environment {
    boolean singleton PK
    text environment
    timestamp_with_time_zone set_at
    text note
  }
  dish {
    bigint id PK
    text slug
    text name
    text name_key
    text summary
    text identity_status
    text publication_state
    timestamp_with_time_zone published_at
    timestamp_with_time_zone created_at
    timestamp_with_time_zone updated_at
  }
  dish_classification {
    bigint dish_id PK,FK
    text scheme PK,FK
    text code PK,FK
  }
  dish_family {
    bigint id PK
    text slug
    text name
    text description
    boolean is_neutral_grouping
    text publication_state
    timestamp_with_time_zone created_at
    timestamp_with_time_zone updated_at
  }
  dish_family_member {
    bigint family_id PK,FK
    bigint dish_id PK,FK
  }
  editor {
    bigint id PK
    text display_name
    timestamp_with_time_zone created_at
  }
  equipment {
    bigint id PK
    text slug
    text label
  }
  ingredient {
    bigint id PK
    text slug
    text canonical_name
    text kind
    boolean composition_declared
    text animal_origin
    text allergen_profile
    text description
  }
  ingredient_alias {
    bigint id PK
    bigint ingredient_id FK
    bigint form_id FK
    text alias
    text alias_key
    text language
    text script
    text region
    boolean is_ambiguous
    text ambiguity_note
  }
  ingredient_allergen {
    bigint id PK
    bigint ingredient_id FK
    bigint form_id FK
    text allergen_code FK
    text status
    text basis
  }
  ingredient_component {
    bigint composite_id PK,FK
    bigint component_id PK,FK
  }
  ingredient_form {
    bigint id PK
    bigint ingredient_id FK
    text slug
    text label
  }
  ingredient_group {
    bigint id PK
    bigint version_id FK
    smallint position
    text name
  }
  ingredient_relation {
    bigint ingredient_a PK,FK
    bigint ingredient_b PK,FK
    text relation PK
    text note
  }
  ingredient_unit_conversion {
    bigint id PK
    bigint ingredient_id FK
    bigint form_id FK
    text unit_code FK
    numeric_12_4 grams_per_unit
    boolean is_estimate
    text basis
    bigint source_id FK
  }
  licence {
    text code PK
    text label
    text url
    boolean allows_commercial
    boolean requires_attribution
    boolean share_alike
    boolean allows_derivatives
  }
  media_asset {
    bigint id PK
    text storage_key
    text source_url
    text creator
    text licence_code FK
    text attribution_text
    date captured_on
    date retrieved_on
    text depicts
    boolean is_ai_generated
    bigint recipe_version_id FK
    text rights_check
    text_array flags
    text edit_note
    boolean is_edited
    text ai_disclosure
    text public_state
    bigint public_reviewed_by FK
    timestamp_with_time_zone public_reviewed_at
  }
  media_link {
    bigint media_id FK
    bigint dish_id FK
    bigint variant_id FK
    bigint recipe_id FK
    text role
    smallint position
    text caption
  }
  place {
    bigint id PK
    text slug
    text name
    text kind
    boolean is_historical
    smallint valid_from_year
    smallint valid_to_year
    numeric_8_5 lat
    numeric_8_5 lng
    boolean coordinates_verified
    text wikidata_qid
    text note
  }
  place_link {
    bigint id PK
    bigint from_place_id FK
    bigint to_place_id FK
    text link_type
    smallint valid_from_year
    smallint valid_to_year
    text note
  }
  preparation_state {
    bigint id PK
    text slug
    text label
  }
  recipe {
    bigint id PK
    text slug
    bigint dish_id FK
    bigint variant_id FK
    timestamp_with_time_zone created_at
    boolean is_synthetic
  }
  recipe_ingredient {
    bigint id PK
    bigint version_id FK
    bigint group_id FK
    smallint position
    bigint ingredient_id FK
    bigint form_id FK
    bigint prep_state_id FK
    text prep_detail
    numeric_12_4 quantity_min
    numeric_12_4 quantity_max
    text unit_code FK
    text qualitative_amount
    boolean is_optional
    smallint alternative_set
    text line_role
    text note
  }
  recipe_publication {
    bigint recipe_id PK,FK
    bigint version_id FK
    timestamp_with_time_zone published_at
    bigint published_by FK
  }
  recipe_step {
    bigint id PK
    bigint version_id FK
    smallint position
    text instruction
    integer timer_seconds
    text timer_label
    numeric_5_1 target_temp_c
  }
  recipe_step_technique {
    bigint step_id PK,FK
    bigint technique_id PK,FK
  }
  recipe_version {
    bigint id PK
    bigint recipe_id FK
    integer version_no
    bigint based_on_version_id FK
    text title
    text intro
    smallint yield_servings
    smallint active_min
    smallint cooking_min
    smallint resting_min
    integer marinating_min
    integer total_min
    text steps_overlap_note
    text difficulty
    numeric_4_2 scale_min
    numeric_4_2 scale_max
    text scale_note
    text food_safety_note
    text change_summary
    timestamp_with_time_zone locked_at
    bigint locked_by FK
    timestamp_with_time_zone created_at
  }
  recipe_version_claim {
    bigint version_id PK,FK
    bigint claim_id PK,FK
    text reliance
  }
  recipe_version_equipment {
    bigint version_id PK,FK
    bigint equipment_id PK,FK
    text note
  }
  source {
    bigint id PK
    text source_key
    text source_type
    text title
    text author
    text publisher
    text url
    text doi
    text isbn
    text archive_ref
    text interview_ref
    timestamp_with_time_zone consent_recorded_at
    date published_on
    text published_precision
    date retrieved_on
    text credibility
    text licence_code FK
    text permitted_use
    text read_status
    text provenance
    text restricted_reason
    bigint replaced_by FK
    text note
    timestamp_with_time_zone created_at
    boolean is_synthetic
  }
  technique {
    bigint id PK
    text slug
    text label
    text description
  }
  unit {
    text code PK
    text label
    text dimension
    numeric_14_6 to_base
    boolean base_is_estimate
  }
  variant {
    bigint id PK
    bigint dish_id FK
    text slug
    text name
    text name_key
    text summary
    text identity_status
    text publication_state
    timestamp_with_time_zone published_at
    timestamp_with_time_zone created_at
    timestamp_with_time_zone updated_at
  }
  variant_characteristic {
    bigint id PK
    bigint variant_id FK
    text aspect
    bigint ingredient_id FK
    text value_text
    text typicality
    bigint claim_id FK
    text public_state
    bigint public_reviewed_by FK
    timestamp_with_time_zone public_reviewed_at
  }
  variant_criterion {
    bigint variant_id PK,FK
    smallint criterion PK
    text result
    text rationale
    bigint assessed_by FK
    timestamp_with_time_zone assessed_at
  }
  verification_event {
    bigint id PK
    bigint version_id FK
    text step
    text outcome
    bigint performed_by FK
    timestamp_with_time_zone performed_at
    boolean is_self_review
    jsonb checklist
    jsonb kitchen_log
    text note
    boolean is_automatic
  }
  dish ||--o{ broader_label : "broader_label_dish_id_dish_id"
  broader_label ||--o{ broader_label_member : "broader_label_member_label_id_broader_label_id"
  variant ||--o{ broader_label_member : "broader_label_member_variant_id_variant_id"
  community |o--o{ claim : "claim_community_id_community_id"
  dish |o--o{ claim : "claim_dish_id_dish_id"
  editor |o--o{ claim : "claim_assessed_by_editor_id"
  editor |o--o{ claim : "claim_public_reviewed_by_editor_id"
  ingredient |o--o{ claim : "claim_ingredient_id_ingredient_id"
  place |o--o{ claim : "claim_place_id_place_id"
  variant |o--o{ claim : "claim_variant_id_variant_id"
  claim ||--o{ claim_evidence : "claim_evidence_claim_id_claim_id"
  claim_evidence_group |o--o{ claim_evidence : "claim_evidence_group"
  source ||--o{ claim_evidence : "claim_evidence_source_id_source_id"
  claim ||--o{ claim_evidence_exception : "claim_evidence_exception_claim_id_claim_id"
  editor ||--o{ claim_evidence_exception : "claim_evidence_exception_approved_by_editor_id"
  claim ||--o{ claim_evidence_group : "claim_evidence_group_claim_id_claim_id"
  claim ||--o{ culinary_association : "culinary_association_claim_id_claim_id"
  community |o--o{ culinary_association : "culinary_association_community_id_community_id"
  cuisine |o--o{ culinary_association : "culinary_association_cuisine_id_cuisine_id"
  dish |o--o{ culinary_association : "culinary_association_dish_id_dish_id"
  place |o--o{ culinary_association : "culinary_association_place_id_place_id"
  variant |o--o{ culinary_association : "culinary_association_variant_id_variant_id"
  dish |o--o{ culinary_name : "culinary_name_dish_id_dish_id"
  dish_family |o--o{ culinary_name : "culinary_name_family_id_dish_family_id"
  variant |o--o{ culinary_name : "culinary_name_variant_id_variant_id"
  claim ||--o{ culinary_relationship : "culinary_relationship_claim_id_claim_id"
  dish |o--o{ culinary_relationship : "culinary_relationship_from_dish_id_dish_id"
  dish |o--o{ culinary_relationship : "culinary_relationship_to_dish_id_dish_id"
  variant |o--o{ culinary_relationship : "culinary_relationship_from_variant_id_variant_id"
  variant |o--o{ culinary_relationship : "culinary_relationship_to_variant_id_variant_id"
  recipe_version |o--o{ cultural_review : "cultural_review_version_id_recipe_version_id"
  variant |o--o{ cultural_review : "cultural_review_variant_id_variant_id"
  classification_term ||--o{ dish_classification : "dish_classification_term"
  dish ||--o{ dish_classification : "dish_classification_dish_id_dish_id"
  dish ||--o{ dish_family_member : "dish_family_member_dish_id_dish_id"
  dish_family ||--o{ dish_family_member : "dish_family_member_family_id_dish_family_id"
  ingredient ||--o{ ingredient_alias : "ingredient_alias_ingredient_id_ingredient_id"
  ingredient_form |o--o{ ingredient_alias : "ingredient_alias_form"
  allergen ||--o{ ingredient_allergen : "ingredient_allergen_allergen_code_allergen_code"
  ingredient ||--o{ ingredient_allergen : "ingredient_allergen_ingredient_id_ingredient_id"
  ingredient_form |o--o{ ingredient_allergen : "ingredient_allergen_form"
  ingredient ||--o{ ingredient_component : "ingredient_component_component_id_ingredient_id"
  ingredient ||--o{ ingredient_component : "ingredient_component_composite_id_ingredient_id"
  ingredient ||--o{ ingredient_form : "ingredient_form_ingredient_id_ingredient_id"
  recipe_version ||--o{ ingredient_group : "ingredient_group_version_id_recipe_version_id"
  ingredient ||--o{ ingredient_relation : "ingredient_relation_ingredient_a_ingredient_id"
  ingredient ||--o{ ingredient_relation : "ingredient_relation_ingredient_b_ingredient_id"
  ingredient ||--o{ ingredient_unit_conversion : "ingredient_unit_conversion_ingredient_id_ingredient_id"
  ingredient_form |o--o{ ingredient_unit_conversion : "ingredient_unit_conversion_form"
  source |o--o{ ingredient_unit_conversion : "ingredient_unit_conversion_source_id_source_id"
  unit ||--o{ ingredient_unit_conversion : "ingredient_unit_conversion_unit_code_unit_code"
  editor |o--o{ media_asset : "media_asset_public_reviewed_by_editor_id"
  licence ||--o{ media_asset : "media_asset_licence_code_licence_code"
  recipe_version |o--o{ media_asset : "media_asset_recipe_version_id_recipe_version_id"
  dish |o--o{ media_link : "media_link_dish_id_dish_id"
  media_asset ||--o{ media_link : "media_link_media_id_media_asset_id"
  recipe |o--o{ media_link : "media_link_recipe_id_recipe_id"
  variant |o--o{ media_link : "media_link_variant_id_variant_id"
  place ||--o{ place_link : "place_link_from_place_id_place_id"
  place ||--o{ place_link : "place_link_to_place_id_place_id"
  editor |o--o{ audit_publication_event : "publication_event_performed_by_editor_id"
  dish ||--o{ recipe : "recipe_dish_id_dish_id"
  variant |o--o{ recipe : "recipe_variant_of_dish"
  ingredient ||--o{ recipe_ingredient : "recipe_ingredient_ingredient_id_ingredient_id"
  ingredient_form |o--o{ recipe_ingredient : "recipe_ingredient_form"
  ingredient_group ||--o{ recipe_ingredient : "recipe_ingredient_group"
  preparation_state |o--o{ recipe_ingredient : "recipe_ingredient_prep_state_id_preparation_state_id"
  recipe_version ||--o{ recipe_ingredient : "recipe_ingredient_version_id_recipe_version_id"
  unit |o--o{ recipe_ingredient : "recipe_ingredient_unit_code_unit_code"
  editor ||--o{ recipe_publication : "recipe_publication_published_by_editor_id"
  recipe ||--o| recipe_publication : "recipe_publication_recipe_id_recipe_id"
  recipe_version ||--o{ recipe_publication : "recipe_publication_version"
  recipe_version ||--o{ recipe_step : "recipe_step_version_id_recipe_version_id"
  recipe_step ||--o{ recipe_step_technique : "recipe_step_technique_step_id_recipe_step_id"
  technique ||--o{ recipe_step_technique : "recipe_step_technique_technique_id_technique_id"
  editor |o--o{ recipe_version : "recipe_version_locked_by_editor_id"
  recipe ||--o{ recipe_version : "recipe_version_recipe_id_recipe_id"
  recipe_version |o--o{ recipe_version : "recipe_version_based_on_version_id_recipe_version_id"
  claim ||--o{ recipe_version_claim : "recipe_version_claim_claim_id_claim_id"
  recipe_version ||--o{ recipe_version_claim : "recipe_version_claim_version_id_recipe_version_id"
  equipment ||--o{ recipe_version_equipment : "recipe_version_equipment_equipment_id_equipment_id"
  recipe_version ||--o{ recipe_version_equipment : "recipe_version_equipment_version_id_recipe_version_id"
  licence ||--o{ source : "source_licence_code_licence_code"
  source |o--o{ source : "source_replaced_by_source_id"
  dish ||--o{ variant : "variant_dish_id_dish_id"
  claim ||--o{ variant_characteristic : "variant_characteristic_claim_id_claim_id"
  editor |o--o{ variant_characteristic : "variant_characteristic_public_reviewed_by_editor_id"
  ingredient |o--o{ variant_characteristic : "variant_characteristic_ingredient_id_ingredient_id"
  variant ||--o{ variant_characteristic : "variant_characteristic_variant_id_variant_id"
  editor |o--o{ variant_criterion : "variant_criterion_assessed_by_editor_id"
  variant ||--o{ variant_criterion : "variant_criterion_variant_id_variant_id"
  editor |o--o{ verification_event : "verification_event_performed_by_editor_id"
  recipe_version ||--o{ verification_event : "verification_event_version_id_recipe_version_id"
```
