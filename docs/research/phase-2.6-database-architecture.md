# Dishverse — Phase 2.6: Database Architecture

Dec 22, 2026 · Amisha

> Repository copy, exported 23 December 2026. Status: Phase 2.6B approved as the development baseline on 23 December 2026. The design files it describes are in [`docs/architecture/database/`](../architecture/database/). File names in sections 1 to 20 are the Phase 2.6 names; Phase 2.6B renamed and extended them.

Written as a design and review phase: no migration was run, no database provisioned and no project dependency installed.

## Phase 2.6B: Database integrity and architecture validation

> **Status:** presented for final review on 23 December 2026. Design only. No Neon database, no migration on any Dishverse database, no Next.js app, no real recipe data, nothing committed. Where this section and sections 1 to 20 differ, this section is current.

**Result.** All 154 regression checks and all 5 concurrency checks pass, on a disposable local PostgreSQL 16.15 database loaded with synthetic fixtures. Every check that grants or refuses access runs as the role that would do the work in production: `dv_editor`, `dv_web_reader` or `dv_owner`. The runner now stops CI on any failure. This was shown by planting a false assertion (exit 3) and a SQL error (exit 1).

**What changed in shape.** The schema stays normalized, keeps its three schemas and keeps the V1 scope. It now has 51 tables (4 added, each closing a gap you listed), 27 views, 1 materialized view and 4 public functions. Seventeen functions run as the owner; each is reviewed below.

### B1. Loopholes confirmed in the 2.6 design

Each row was reproduced against the original 2.6 files before it was fixed, and now has a regression test.

| # | Loophole in 2.6 | Effect | Fixed by | Test |
| --- | --- | --- | --- | --- |
| L1 | Any session could switch on `dishverse.metadata_correction` | Any edit to a locked, published version | Corrections only inside owner-run functions; the setting is gone | R28 |
| L2 | A trigger checked only the destination version | An editor could move an ingredient off a locked, published version | Old and new versions both checked; rows cannot move between versions | R26, R26b, R27 |
| L3 | Public views called content functions that the website role could not run | **The website role could not read `pub.recipe` at all** | Public views call no content functions; tested by reading every public view as `dv_web_reader` | R32a to R32c |
| L4 | Editors could write `locked_at` | An incomplete draft could be locked without validation | Column privilege plus trigger; validation re-runs at lock time, even for the owner | R23, R24, R25 |
| L5 | Editors could insert verification events; an empty checklist counted | A draft could reach Editorial reviewed with `{}` | Events recorded only by `content.record_verification`; required checklist and kitchen-log fields | R06 to R08, R37a |
| L6 | Status used the latest event per step only | After Source verified was revoked and passed again, the old review still counted | A step counts only if it was recorded after the step before it | R30a to R30g |
| L7 | Any assessed claim on a public dish was public | Unreviewed, disputed and legend claims leaked | Explicit claim approval, checked live | R10 to R13c |
| L8 | Functions were executable by PUBLIC | Any role could call editorial operations | No function in the three schemas runs for PUBLIC | R39, R41 |
| L9 | Owner-run functions were owned by a superuser | A mistake inside one ran with superuser rights | Every object owned by `dv_owner`, a plain role | R38 |
| L10 | Comparison accepted one variant or any list | Meaningless or cross-dish comparisons | Two or three distinct public variants of one dish | R45a to R46d |

The tests also found two faults in the first 2.6B drafts before they shipped. A checklist check returned NULL, which a CHECK constraint accepts. And the claim and live-recipe views re-ran the evidence check for every row (8.8 s on tiny data, now 17 ms).

### B2. Changes, with reasons

| Area | Change | Why |
| --- | --- | --- |
| Evidence | `content.claim_problem` lists every rule a claim breaks. Source verified is refused while any relied claim breaks one. Disputed claims may support only optional features. | Requirement 1: evidence rules enforced before Source verified |
| Evidence | `claim_evidence_exception` records a justified exception (independent-source count or credibility). Full reading has no exception. | Exceptions documented, never silent |
| Records | `checklist_complete` and `kitchen_log_complete` require named fields; a missing field gives false, never NULL | Empty or partial records cannot pass |
| Status | `content.version_state` view: each step must postdate the step before it, ordered by event id | A revoked step cannot be bypassed by a stale review |
| Publication | `public_state` and reviewer on claims, characteristics and media, set only by approval functions; approval is withdrawn automatically when the record changes | Explicit eligibility (requirement 2) |
| Publication | A variant is public only while it has a live Editorial reviewed recipe; `publish_recipe_version(..., p_publish_parents => true)` publishes dish, variant and first recipe in one transaction; revocation withdraws automatically | No circular prerequisite; no empty variant pages |
| Immutability | Lock, correction, verification and publication happen only inside owner-run functions (`in_controlled_operation`); the lock takes the row lock first, then validates | Replaces the custom setting; safe under concurrency |
| Privileges | Column-level write grants; no direct writes to verification or publication; fixed `search_path = pg_catalog, ext, pg_temp`; extensions in their own `ext` schema; default privileges revoke PUBLIC execute | Requirement 4 |
| Comparison | Canonical ingredient plus form (another form is Related, never Exact); optional and alternative lines shown as such; 2 to 3 distinct variants of one dish | Requirement 5 |
| Allergens and diet | Form-specific allergens; alternatives (“depends on choice”); composition cycles refused; a truncated traversal is unknown; vegetarian excludes egg, with egg and vegan stated separately | Requirement 6 and decision 4 |
| Search | Results re-checked against the live public views; the index refreshes inside every controlled operation; ingredient forms are searchable; `pub.ingredient_recipe` links ingredients to recipes | Requirement 7 and decision 5 |

### B3. Requirements traceability: the eight gaps

| Requirement | 2.6 | 2.6B implementation | Tests |
| --- | --- | --- | --- |
| Ingredient-specific density and unit conversions | Missing | `ingredient_unit_conversion` and `recipe_ingredient_grams`; with no recorded conversion, no grams are shown (never guessed) | R52a, R52b |
| Meal and course classification | Missing | `classification_term`, `dish_classification`, `pub.dish_classification` | R53 |
| Regional variant criteria | Stored, not enforced | An approved variant must pass all four criteria (checked at commit) | R55 |
| Source provenance and permitted use | Partial | `source.provenance`, `restricted_reason` (forces `no_use`); `no_use` sources cannot support claims and are never public | R05, R56a, R56b |
| Public technique and equipment | Missing | `pub.recipe_step_technique`, `pub.recipe_equipment` | R54 |
| Media publication eligibility | View filter only | Approval plus a live rule check: commercial-compatible licence, no blocking flag, AI disclosure, recipe photos only for a kitchen-tested version | R20a to R20h |
| Ingredient-form search | Missing | Form labels and form-specific aliases indexed; results carry `form_slug` | R57 |
| Search after withdrawal or revocation | Refresh only | Live filter at query time plus refresh in every controlled operation | R21, R30d |

Decisions of 22 December, as applied: backups go to encrypted private storage and dumps are git-ignored (1); editorial scripts use `dv_editor`, whose rights are tested (2); the search threshold stays at 0.3 until the vertical slice (3); egg-excluding vegetarian (4); only ingredients in public content are searchable, linked to recipes (5); PostgreSQL 16, as tested, to be confirmed on Neon (6).

### B4. Privilege and publication-safety audit

| Capability | `dv_owner` | `dv_editor` | `dv_web_reader` |
| --- | --- | --- | --- |
| Owns every schema, table, view and function | Yes (R38) | No | No |
| Read editorial tables and audit | Yes | Yes | No (R33) |
| Write content | Yes | Yes, except publication and lock columns (R37a to R37e) | No (R36a, R36b) |
| Write `verification_event`, `recipe_publication`, audit | Only through controlled functions | No; through functions only | No |
| Read public views | Yes | Yes | Yes: all 16 return rows (R32a, R32c) |
| Read the raw search index | Yes | Yes | No; only through `pub.search` (R34) |
| Run editorial functions | Yes | Yes | No (R35) |
| Run public functions | Yes | Yes | Yes (R32b) |

**Owner-run (SECURITY DEFINER) functions, 17 in total (R40b).** Each has `search_path = pg_catalog, ext, pg_temp` (R40a), no PUBLIC execute (R39), and the owner `dv_owner` (R38):

- recipe versions: `lock_version`, `correct_version_text`, `correct_ingredient_note`;
- verification and publication: `record_verification`, `publish_recipe_version`, `withdraw_recipe`, `withdraw_dish`;
- approvals: `approve_claim_for_publication`, `approve_characteristic_for_publication`, `approve_media_for_publication`, `unapprove`;
- search and audit: `refresh_search`, `audit.log_change`;
- the four public functions.

No writable schema is on any search path (R40c). The roles do not inherit from each other (R42).

**Leak surfaces checked.** Each surface below hides unapproved claims, legends where they don’t belong, provisional variants, drafts, revoked versions and non-commercial media:

- `pub.claim`
- `pub.claim_source`
- `pub.variant_characteristic`
- `compare_characteristics`
- `compare_recipe_ingredients`
- `dishes_for_place`
- `pub.map_point`
- `pub.search`
- `pub.media`

Covered by tests R10 to R21 and R30.

### B5. Drizzle schema and migrations

The complete schema (`drizzle-schema.ts`) covers all 51 tables. It was checked in a throwaway sandbox outside the Dishverse repository, with drizzle-orm 0.45.4 and drizzle-kit 0.31.11:

- it type-checks under `strict`;
- the SQL drizzle-kit generates from it applies cleanly;
- a structural comparison of every column, constraint and index (719 lines) matches the SQL design except one foreign key that Drizzle cannot express, which is owned by a custom migration;
- a second generate reports no changes.

The ownership split and the CI drift check are in `MIGRATIONS.md`.

### B6. Behaviour changes to note

- **Allergens.** A recipe with optional cashews and an undeclared spice blend now shows tree nut as **unknown**, not “contains if optional used”. The old label implied the dish is nut-free without the cashews, which the blend makes unknowable (T25).
- **Search for “Kolkata biryani”.** This now finds the dish, not the Kolkata variant: in the fixtures that variant has no live recipe, so under the new rule it is not public.
- **Place results.** These now follow current containment only. Ambur’s pre-2019 link to Vellore district is kept but no longer walked, so Vellore does not list Ambur.
- **Comparing recipes.** Recipe comparison needs each recipe to represent a different variant. Two recipes of the same variant cannot be compared in V1.

### B7. Remaining limitations

- **Editor identity is recorded, not authenticated.** Functions take an editor id; anyone with the editor role can record any id. This is acceptable for a solo V1. Mapping login roles to editors is a later option.
- **Records are attestations.** The database can require a complete kitchen log and a full-read flag, but it cannot prove that someone cooked the recipe or read the book.
- **The owner role can bypass the controlled functions.** Its direct writes are still validated, and the public views still filter live, but nothing is withdrawn or refreshed automatically (shown by R21). Use the owner credentials for migrations only.
- **Evidence that changes after Source verified does not revoke the step.** The recipe disappears from public views at once, but its internal status still reads Editorial reviewed until an editor records a revocation.
- **Search refreshes inside every publication**, taking a lock that makes publications wait for each other. That’s fine at V1 volume (about 50 ms on the fixtures), but it hasn’t been measured at scale.
- **Not verified on Neon yet:**
  - pg\_trgm with a C-locale database (Devanagari);
  - extensions in their own schema;
  - role creation without `neon_superuser`;
  - PostgreSQL 16 availability.
- **No timings beyond the fixtures.** The 8.8 s view found in this pass shows that the query plans need checking on generated volumes.

### B8. Recommendation for Phase 2.7

I recommend approving the SQL and Drizzle design for implementation, on these conditions:

1. Start Phase 2.7 with the Neon checks listed in B7, on a throwaway Neon branch.
2. Build CI first: migrations in order, `run_all.sh`, then the drift check.
3. Write the editorial CLI scripts against `dv_editor` only.
4. Then build the biryani vertical slice, tuning search thresholds with real queries and checking query plans on generated volumes.

The Phase 2.7 work itself starts only on your explicit approval.

## 1. Executive summary

> **Status:** this summary describes the Phase 2.6 design as presented on 22 December 2026. The Phase 2.6B section above supersedes it where they differ (51 tables, 154 regression and 5 concurrency checks).

**Recommendation:** a normalised PostgreSQL schema of 47 tables in three schemas, with JSONB only for checklists, kitchen logs and audit snapshots. Editorial data lives in `content`, history in `audit`, and the website can read only the `pub` views.

**How the approved rules are enforced**

- A recipe’s optional variant must belong to the same dish, by a composite foreign key.
- Recipe versions are freely editable as drafts and frozen once locked. A material change means a new version, which starts at Draft and inherits nothing.
- Recipe status is derived from append-only verification events; claim status is assigned by an editor with a rationale.
- Only an Editorial reviewed version, of a published dish and an approved variant, can be published, through a pointer the public pages follow. New drafts never replace the live version.
- Allergens propagate with “unknown” for undeclared blends and “contains if optional used” for optional lines.
- Sources accept URL, DOI, ISBN, archive references or consented interviews; independence is grouped per claim.

**Evidence:** the design files load into PostgreSQL 16.15, and **39 of 39** automated checks passed on synthetic fixtures. The five example searches work, including Devanagari.

**One finding needs action first:** on a database with the C character type, pg\_trgm found no trigrams in Devanagari text (measured). Neon is reported to default to the C locale. Phase 2.7 should start by checking this on a Neon branch.

**Not needed in V1:** PostGIS, a separate search engine, a graph database, user accounts.

**Part A:** prepared in a staging copy (17 files), not applied, because folder access to `~/projects/dishverse` was not granted.

**Open decisions for Amisha:** private backup location, how editorial writes happen in V1, “vegetarian” wording, search tuning, ingredient search scope and the Postgres version (section 17.3).

| # | Deliverable | Section |
| --- | --- | --- |
| 1 | Architecture report | this document |
| 2 | Requirements traceability matrix | 2 |
| 3 | Alternatives and decision | 3 |
| 4 | ER diagram | 4 |
| 5 | Data dictionary | 5 (+ SQL files) |
| 6 | Drizzle schema design | 6 (+ proposal file) |
| 7 | Constraint and validation matrix | 7 |
| 8 | Publication lifecycle | 8 |
| 9 | Search architecture and queries | 9 |
| 10 | Comparison queries | 10 |
| 11 | Geographic queries | 11 |
| 12 | Indexing and performance | 12 |
| 13 | Security and operations | 13 |
| 14 | Migration strategy | 14 |
| 15 | Biryani walkthrough | 15 |
| 16 | Database test cases | 16 |
| 17 | Risks and open decisions | 17 |
| 18 | Phase 2.7 plan | 18 |

## 2. Requirements traceability matrix

Every database requirement below comes from an approved or conditionally approved document: the master specification (MS), Phase 2.3, Phase 2.4, Phase 2.5, or the decisions recorded on 22 December 2026 (D22). “Proved” names the automated check in section 16 that exercises the rule against synthetic data.

| # | Requirement | From | Entities | Enforced by | Query or view | Proved |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Dish family, dish, optional variant, recipe, recipe version | 2.4 | dish\_family, dish\_family\_member, dish, variant, recipe, recipe\_version | FKs; composite FK recipe(variant\_id, dish\_id) | pub.dish, pub.variant, pub.recipe | T01, T03 |
| R02 | A dish can belong to several families; neutral “Rice dishes” grouping with no ancestry claim | 2.4, D22 | dish\_family\_member, dish\_family.is\_neutral\_grouping | PK on the pair | — | fixture |
| R03 | No duplicate culinary identities | 2.4 | dish.name\_key, variant (dish\_id, name\_key) | unique indexes on normalised names | — | T04 |
| R04 | Variants pass a four-part test; provisional variants stay hidden | 2.4, 2.5, D22 | variant.identity\_status, variant\_criterion | CHECK: only approved variants can be published; public views filter | pub.variant | T05, T24, T35 |
| R05 | Broader regional labels (Malabar, Arcot) group variants and get no V1 page | 2.5, D22 | broader\_label, broader\_label\_member | no page table exists for them | search returns the member variants, flagged | T36 |
| R06 | Typed relationships with status, confidence, note and sources | 2.4 | culinary\_relationship, claim | CHECK on type; claim\_id NOT NULL | — | fixture |
| R07 | Unresolved identities stay separate records | 2.4 | culinary\_relationship rel\_type identity\_unresolved | CHECK | — | fixture |
| R08 | Geography: contained in, overlaps, historically related; historical vs modern places | 2.4 | place, place\_link | CHECK on link type; cycle trigger | pub.dishes\_for\_place | T28–T30 |
| R09 | Communities and cuisines are not places | 2.5 | community, cuisine, culinary\_association | exactly-one-target CHECK | pub.map\_point | fixture |
| R10 | Origin claims, traditional areas, popular in, diaspora | 2.4 | culinary\_association.role | CHECK; claim\_id NOT NULL | pub.dishes\_for\_place | T30 |
| R11 | Ingredient identity, form, alias, preparation state | 2.4, 2.5 | ingredient, ingredient\_form, ingredient\_alias, preparation\_state | composite FK (form, ingredient) | search | T07 |
| R12 | Ambiguous aliases (dhaniya, dalchini, mutton, curd) | 2.4, 2.5 | ingredient\_alias.is\_ambiguous, ambiguity\_note | deferred constraint trigger | search flags them | T06, T07 |
| R13 | Three comparison states: exact, related, different | 2.4 | ingredient\_relation | ordered pair CHECK | pub.compare\_recipe\_ingredients | section 10 |
| R14 | Quantities, ranges, units, qualitative amounts; precise scaling | 2.4, MS | recipe\_ingredient, unit | numeric(12,4); range and pairing CHECKs | — | fixture |
| R15 | Ingredient groups, steps, timers, equipment, techniques | MS, 2.5 | ingredient\_group, recipe\_step, recipe\_step\_technique, recipe\_version\_equipment, technique, equipment | position uniqueness; timer label CHECK | pub.recipe\_step | fixture |
| R16 | Optional and alternative ingredients, still subject to allergen and safety checks | 2.4, D22 | recipe\_ingredient.is\_optional, alternative\_set | validation: a set needs 2+ lines | version\_allergen | T25 |
| R17 | Unknown allergen status; never infer “free from”; composites | 2.4 | ingredient.allergen\_profile, ingredient\_component, ingredient\_allergen | CHECK: undeclared composite can’t claim a complete profile | content.version\_allergen | T25–T27 |
| R18 | Recipe versions immutable; metadata corrections audited | 2.4 | recipe\_version.locked\_at, audit.change\_log | triggers; correction function | — | T11–T14 |
| R19 | A materially changed version starts at Draft and inherits nothing | 2.4, D22 | recipe\_version.based\_on\_version\_id; verification\_event per version | status derived per version | content.version\_status | T19 |
| R20 | Four statuses, calculated, never set by hand | MS, 2.3 | verification\_event | append-only; ordered steps; status function | content.version\_status | T15–T18 |
| R21 | Only Editorial reviewed or higher goes live | MS | recipe\_publication | publication trigger | pub.recipe | T20, T21 |
| R22 | Drafts never leak; new drafts don’t replace the live version | D22 | recipe\_publication pointer; pub schema | role grants; views read the pointer | pub.\* | T22, T23, T40 |
| R23 | Cultural review separate from verification | 2.3, D22 | cultural\_review | separate table, no status link | — | — |
| R24 | Sources: books, DOI, ISBN, archives, consented interviews, not only URLs | D22 | source | locator CHECK; interview consent CHECK | pub.claim\_source | T31, T32 |
| R25 | Claim status assigned by an editor with documented evidence | D22 | claim.evidence\_status, historical\_status, rationale | CHECK: assessed needs rationale, editor, date | pub.claim | T33 |
| R26 | Independence assessed per claim; repeats count once | 2.4, D22 | claim\_evidence\_group | composite FK (group, claim) | — | fixture C9018 |
| R27 | Recipe relies on listed claims | 2.5 | recipe\_version\_claim | validation before lock | — | T09 |
| R28 | Media: commercial licence, attribution, no AI image as a recipe photo, no stock as recipe photo | 2.3 | media\_asset, media\_link, licence | CHECKs on AI and recipe\_result | pub.media | view logic |
| R29 | Only commercially usable material in production | 2.3 | licence.allows\_commercial, source.permitted\_use | pub.media filter | pub.media | view logic |
| R30 | Search: names, variants, English and Hindi aliases, Devanagari, typos, ingredients, published only | MS, D22 | pub.search\_entry | built from pub views only | pub.search | T34–T36 |
| R31 | Side-by-side comparison with missing and disputed data explicit; no flavour scores | MS, D22 | variant\_characteristic, claim | typicality CHECK | pub.compare\_characteristics | T37, T38 |
| R32 | Publication and audit history | D22 | audit.publication\_event, audit.change\_log | append-only triggers | — | T13, T18 |
| R33 | No user accounts or community submissions in V1 | D22 | editor (attribution only) | no auth tables | — | — |

### Contradictions found and how this design resolves them

| # | Conflict | Resolution |
| --- | --- | --- |
| X1 | “Versions are immutable” (2.4) vs “editors can save incomplete drafts” (D22) | A version is editable while it is a draft. Locking freezes it for good. Only locked versions can be verified or published. |
| X2 | Phase 2.4 said statuses are calculated; D22 says claim confidence is assigned by an editor | Two different things. **Recipe** status is derived from recorded verification events. **Claim** status is set by an editor with a written rationale; source counts are shown only as context. |
| X3 | Master spec said a change resets Kitchen tested to Editorial reviewed; 2.4 says a material change creates a new Draft version | 2.4 wins (corrected in the spec on 22 December). Verification belongs to one version id, so nothing carries over. |
| X4 | Phase 2.5 proposed that optional ingredients are exempt from the Source verified rule; D22 keeps them under allergen and safety checks | Exempt from the claim count only. Allergen propagation includes optional lines as “contains if optional used”. |
| X5 | Phase 2.5 proposed an “owner confirmation” step for source links | Replaced by an ordinary Source verified event recorded by a named editor. |
| X6 | “Vegetarian” means different things (egg) | The diet view reports vegetarian status and an egg flag separately. |
| X7 | Search must handle Devanagari; Neon databases are reported to default to the C locale, where pg\_trgm ignores non-ASCII letters | Measured locally (section 9). Create the database with a UTF-8 character type, or fall back to romanised search keys. A first check on Neon is step 1 of Phase 2.7. |

## 3. Architecture alternatives and decision

**Decision: a conventional normalised relational schema, with JSONB in exactly three places.** It is the simplest design that can enforce the approved rules inside the database, which matters most for a solo developer who cannot review every write by hand.

| Criterion | A. Normalised relational | B. Relational with selective JSONB | C. Entity-attribute-value or graph-like |
| --- | --- | --- | --- |
| Enforces “a variant belongs to its dish” | Yes, by composite foreign key | Yes, for the relational parts | No; needs application code |
| Enforces quantities, units and ranges | Yes, by type and CHECK | Only if quantities stay relational | No; values are untyped text |
| Immutable versions and publication gate | Triggers on known tables | Same, but JSON payloads are harder to compare | Very hard: every attribute row must be guarded |
| Comparison of variants side by side | Plain joins | Plain joins plus JSON extraction | Pivot queries on every read |
| Search across names and aliases | One materialised view | Same | Same, with more joins |
| Schema changes for a new attribute | A migration | No migration for JSON fields | No migration |
| Type safety in TypeScript with Drizzle | Full | Full for columns; JSON needs a typed shape | Weak |
| Risk for a solo developer | Low: errors are rejected at write time | Low if JSON is kept to non-queried data | High: wrong data is accepted silently |

**Where JSONB is used, and why it is safe there**

1. `verification_event.checklist`: the editorial checklist answers. They are read as a record of what was checked, never filtered on.
2. `verification_event.kitchen_log`: what happened in a kitchen test. Free-form by nature, kept as history.
3. `audit.change_log.old_row` and `new_row`: snapshots of changed rows.

Everything that is filtered, joined, compared or shown as a fact stays in typed columns.

**Rejected on purpose**

- **Graph database or EAV:** the relationship graph is small (tens of edge types, thousands of edges at most) and every edge needs evidence and a status. Postgres foreign keys and recursive queries handle it.
- **PostGIS:** no V1 requirement needs spatial operations (section 11).
- **A separate search engine or vector database:** Postgres full-text search plus pg\_trgm covers the V1 cases, measured on synthetic data in section 9.
- **Microservices:** one database, one Next.js application, SQL functions for the rules that must never be bypassed.

## 4. Entity relationship model

*The diagram is in [`docs/architecture/erd.md`](../architecture/erd.md): a domain overview and the complete 51-table diagram generated from the schema.*

47 tables. Cardinalities as 1:n, n:m, 0..1. The website reads only the pub views.\
n:m\
backed by claims\
versions rely on claims\
used in lines\
1:n\
Culinary identity · dish\_family n:m dish (dish\_family\_member) · dish 1:n variant, approved or provisional · variant 1:4 variant\_criterion (the variant test) · broader\_label n:m variant (Malabar, Arcot) · dish or variant 1:n culinary\_name · dish or variant n:m culinary\_relationship · variant 1:n variant\_characteristic · dish 1:n recipe; variant 0..1:n recipe (see Recipes)\
Places, communities, cuisines · place n:m place (place\_link) · contained\_in, overlaps, historically\_related\_to · modern and historical places, dated links · community; cuisine (not places) · dish or variant 1:n culinary\_association · association n:1 place, community or cuisine · roles: origin claim, traditional area, diaspora\
Sources, claims, evidence · claim n:m source (claim\_evidence, with stance) · claim 1:n claim\_evidence\_group (independence) · source n:1 licence; URL, DOI, ISBN or archive · status set by an editor, with a rationale · relationship, association, characteristic · each n:1 claim\
Ingredients · ingredient 1:n ingredient\_form · ingredient 1:n ingredient\_alias (language, script) · ingredient n:m ingredient (related, confused) · composite n:m component (declared blends) · ingredient n:m allergen (contains, may contain) · vocabularies: unit, preparation\_state\
Recipes and immutable versions · recipe 1:n recipe\_version (locked = frozen) · version 1:n ingredient\_group 1:n recipe\_ingredient · line n:1 ingredient, form, unit, prep state · quantity range, optional, alternative set · version 1:n recipe\_step n:m technique · version n:m equipment; version n:m claim · version 0..1 based\_on\_version (provenance only) · Derived, never typed: status, allergens, diet\
Review, media, publication, audit · version 1:n verification\_event (append-only) · variant or version 1:n cultural\_review · recipe 1:0..1 recipe\_publication n:1 version · media\_asset n:1 licence; 1:n media\_link · editor 1:n events (attribution, not a login) · audit.publication\_event, audit.change\_log · pub schema: views over published rows only

The two highlighted domains own the content that changes most: culinary identities and recipe versions. Every typed relationship, association and characteristic points to a claim, and every recipe version lists the claims it relies on.

### 4.1 Key cardinalities

| From | To | Cardinality | Optional? | Owner on delete |
| --- | --- | --- | --- | --- |
| dish | variant | 1 to many | a dish may have none | dish (restrict) |
| dish | recipe | 1 to many | — | dish (restrict) |
| variant | recipe | 0 or 1 to many | variant optional; must match the recipe’s dish | dish (restrict) |
| recipe | recipe\_version | 1 to many | — | recipe (restrict) |
| recipe | recipe\_publication | 1 to 0 or 1 | unpublished recipes have none | recipe |
| recipe\_version | ingredient\_group, recipe\_ingredient, recipe\_step | 1 to many | drafts may be empty | version (cascade while a draft; blocked once locked) |
| recipe\_ingredient | ingredient | many to 1 | form and preparation state optional | ingredient (restrict) |
| recipe\_version | verification\_event | 1 to many | — | append-only |
| claim | source | many to many via claim\_evidence | — | claim (cascade evidence); source (restrict) |
| place | place | many to many via place\_link | — | place (cascade links) |
| dish or variant | place, community or cuisine | many to many via culinary\_association | exactly one of each side | subject (cascade); claim (restrict) |
| ingredient | allergen | many to many via ingredient\_allergen | no row means “does not contain” only if the profile is complete | ingredient (cascade) |
| media\_asset | dish, variant or recipe | many to many via media\_link | — | media (cascade links) |

**Ownership boundaries:** editorial tables live in the `content` schema and are written only by the editor role. History lives in `audit` and is append-only. The website sees only the `pub` schema.

## 5. PostgreSQL data dictionary

47 tables in two schemas (`content` for editorial data, `audit` for history), 10 public views and 4 public functions in a third schema (`pub`), and one materialised search view. The full column-level SQL is in the files delivered with this report (`01_schema.sql` to `05_views_roles.sql`, about 1,300 lines). It loads cleanly into PostgreSQL 16.

### 5.1 Conventions

| Choice | Decision | Why |
| --- | --- | --- |
| Primary keys | `bigint GENERATED ALWAYS AS IDENTITY` | Compact, ordered, fast joins. No distributed writes need UUIDs. Identity columns are Drizzle’s recommended sequence type. |
| Public identifiers | `slug` text, unique, checked by `content.slug_ok` (lower-case letters, digits, single hyphens, 80 characters) | URLs never expose internal ids, and a slug can be kept stable when a name is corrected. |
| Research keys | `source_key` S0001 style, `claim_key` C0001 style | Match the keys used in the research reports. |
| Timestamps | `timestamptz`, default `now()` | One unambiguous instant; displayed in the reader’s time zone. |
| Dates with partial precision | `date` plus a precision column (day, month, year, unknown) | Sources often give only a year. |
| Fixed lifecycle states | `text` with a CHECK list, mirrored as a TypeScript union | Adding a value is a one-line migration; Postgres enum values cannot be removed. |
| Vocabularies that editors extend | Lookup tables: unit, allergen, licence, technique, equipment, preparation\_state | New values need no migration and can carry attributes (for example a unit’s conversion factor). |
| Quantities | `numeric(12,4)`; scaling factors `numeric(4,2)` | Exact decimal arithmetic. Doubling 0.25 g of saffron gives exactly 0.5 g. Drizzle returns numeric as a string, so no float rounding in TypeScript either. |
| Coordinates | `numeric(8,5)` latitude and longitude | About 1 m precision, more than a map pin needs, with no PostGIS. |
| Normalised names | Stored generated column `name_key = content.search_key(name)` | Duplicate checks and search use the same normalisation: Unicode NFC, lower case, Latin accents removed, zero-width joiners removed. |
| “Exactly one subject” columns | Several nullable foreign keys plus `CHECK (num_nonnulls(...) = 1)` | Real foreign keys instead of a polymorphic id that Postgres cannot check. |
| Deletion | Culinary records are never hard-deleted once referenced (`ON DELETE RESTRICT`); they are withdrawn. Child rows of a draft cascade with their parent. | Keeps evidence and history intact. |

### 5.2 Culinary identity

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| dish\_family | A grouping of dishes | id; slug | publication\_state list | slug | restrict while dishes link to it | rice-dishes, “Rice dishes”, neutral grouping |
| dish\_family\_member | Many-to-many family membership | (family\_id, dish\_id) | — | dish\_id | restrict | (rice-dishes, biryani) |
| dish | One culinary identity | id; slug; name\_key | published only if identity approved and published\_at set | name\_key | restrict | biryani, approved, draft |
| variant | Regional variant of exactly one dish | id; (dish\_id, slug); (dish\_id, name\_key); (id, dish\_id) | same publish rule | — | restrict | thalassery under biryani, approved |
| variant\_criterion | The four-part variant test | (variant\_id, criterion) | criterion 1–4; result pass, partial, fail, unresolved | — | cascade with variant | (memoni, 3, unresolved) |
| broader\_label | Malabar, Arcot | id; (dish\_id, name\_key) | — | — | restrict | “Malabar biryani” |
| broader\_label\_member | Variants a label covers | (label\_id, variant\_id) | — | — | cascade with label | (Malabar biryani, thalassery) |
| culinary\_name | Other names, spellings, translations | id; (subject, name\_key, language) | exactly one subject; BCP 47 language; ISO 15924 script; ambiguous names need a note | name\_key | cascade with subject | (biryani, "बिरयानी", hi, Deva) |
| culinary\_relationship | Typed link between dishes or variants | id; unique per pair and type | one from, one to, no self-link; claim required | unique index | restrict on claim | biryani related\_to pulao, claim C0050 |

### 5.3 Places, communities and associations

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| place | Modern or historical place | id; slug; wikidata\_qid | coordinate ranges; both or neither; historical kinds must be flagged historical | (lat, lng) partial | restrict when referenced | thalassery-town, 11.748, 75.489 |
| place\_link | contained\_in, overlaps, historically\_related\_to | id; (from, to, type, valid\_from\_year) | no self-link; no containment cycle (trigger) | (to\_place\_id, link\_type) | cascade with place | ambur-town contained\_in tirupattur-district from 2019 |
| community | A community, not a place | id; slug | — | — | restrict | mappila |
| cuisine | A cuisine label | id; slug | — | — | restrict | kerala-cuisine |
| culinary\_association | Dish or variant linked to a place, community or cuisine, with a role and a claim | id | one subject; one target; role list | place, community, dish, variant | restrict on claim | (kolkata, kolkata-city, origin\_claim, C0018) |

### 5.4 Sources, claims and evidence

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| source | A book, article, page, archive item, dataset or consented interview | id; source\_key | at least one of URL, DOI, ISBN, archive reference, interview reference; DOI and ISBN patterns; interviews need recorded consent | — | restrict while cited | S0049, book, ISBN 8125013490, not read |
| licence | Licence terms | code | — | — | restrict | CC-BY-SA-4.0, commercial allowed, share-alike |
| claim | One statement with editor-assigned status | id; claim\_key | at least one subject; an assessed claim needs rationale, editor and date | dish\_id, variant\_id | restrict while used | C0025 “cashews and raisins are typical”, disputed |
| claim\_evidence\_group | Sources that repeat one original, for one claim | id; (claim\_id, label); (id, claim\_id) | rationale required | — | cascade with claim | “Descendant account” |
| claim\_evidence | Source supports, contradicts or qualifies a claim | id; (claim\_id, source\_id) | stance list; group must belong to the same claim | source\_id | cascade with claim; restrict on source | (C0018, S0040, contradicts, group “Descendant account”) |

### 5.5 Ingredients

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| ingredient | Canonical identity | id; slug | an undeclared composite cannot claim a complete allergen profile | — | restrict while used | garam-masala, composite, incomplete |
| ingredient\_form | Form of one ingredient | id; (ingredient\_id, slug); (id, ingredient\_id) | — | — | cascade | basmati-rice / aged-raw |
| ingredient\_alias | Name in a language and script | id; (ingredient\_id, alias\_key, language) | ambiguous needs a note; shared text must be ambiguous everywhere (deferred trigger) | alias\_key | cascade | (coriander-seed, "धनिया", hi, Deva, ambiguous) |
| ingredient\_relation | Related or commonly confused pairs | (a, b, relation) | a < b, stored once | — | cascade | (jeerakasala, seeraga samba, related) |
| ingredient\_component | Declared make-up of a blend | (composite, component) | no self-reference | — | cascade / restrict | (house blend, green cardamom) |
| ingredient\_allergen | Contains or may contain | (ingredient, allergen) | status list | — | cascade | (cashew, tree\_nut, contains) |
| allergen, unit, preparation\_state, technique, equipment | Controlled vocabularies | code or slug | unit conversion only for mass and volume | — | restrict | tbsp = 15 ml |

### 5.6 Recipes and versions

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| recipe | Stable identity of a recipe | id; slug; (id, dish\_id) | optional variant must belong to the same dish (composite FK) | dish\_id, variant\_id | restrict | thalassery-chicken-biryani |
| recipe\_version | One frozen or draft version | id; (recipe\_id, version\_no); (id, recipe\_id) | non-negative times; scale range; a derived version needs a change summary | — | restrict; locked versions cannot be deleted | v1, locked, 6 servings |
| ingredient\_group | Named group in a version | id; (version\_id, position) | — | — | cascade with a draft | “Garnish” |
| recipe\_ingredient | One ingredient line | id; (group\_id, position) | quantity range; quantity and unit together; an amount, a qualitative amount or optional; form belongs to ingredient | version\_id, ingredient\_id | cascade with a draft | cashew, 40 g, optional |
| recipe\_step | Ordered step with optional timer | id; (version\_id, position) | a timer needs a label | — | cascade with a draft | step 3, 780 s “Rice” |
| recipe\_step\_technique | Techniques used in a step | (step, technique) | — | — | cascade | (step 7, dum) |
| recipe\_version\_equipment | Equipment for a version | (version, equipment) | — | — | cascade | (v1, handi) |
| recipe\_version\_claim | Claims a version relies on | (version, claim) | reliance list | — | cascade / restrict | (v1, C0020, characteristic) |
| variant\_characteristic | Sourced typical characteristic of a variant | id | aspect and typicality lists; claim required | (variant\_id, aspect) | cascade with variant | (ambur, rice, seeraga samba, typical) |

### 5.7 Verification, review, media, publication, audit

| Table | Purpose | Keys and uniques | Main checks | Indexes | On delete | Example |
| --- | --- | --- | --- | --- | --- | --- |
| verification\_event | One Source verified, Editorial reviewed or Kitchen tested event | id | append-only; order enforced; editorial pass needs a checklist; kitchen pass needs a log | (version\_id, step, performed\_at) | never deleted | (v1, source\_verified, passed) |
| cultural\_review | A consented review by a community member or expert | id | one subject; consent recorded | — | restrict | (memoni, community\_member, endorsed\_with\_changes) |
| media\_asset | One image with licence and attribution | id; storage\_key | AI images only as illustrations; recipe-result photos must name their version | — | restrict | Commons photo, CC BY-SA 4.0 |
| media\_link | Image placed on a page | (media, subject) | one subject | — | cascade | hero image for kolkata |
| recipe\_publication | The one live version per recipe | recipe\_id | version must belong to the recipe; gate trigger | — | removed on withdrawal | (thalassery recipe, v1) |
| editor | Name for attribution; not a login | id; display\_name | — | — | restrict | “Editor A” |
| audit.publication\_event | Publish, replace and withdraw history | id | append-only | — | never deleted | replace v1 → v2 |
| audit.change\_log | Row history and corrections | id | append-only | (table, row, time) | never deleted | CORRECTION, “Typo fix in intro” |

## 6. Proposed Drizzle schema design

Drizzle describes tables, columns, keys, unique constraints and CHECK constraints in TypeScript and generates migrations from them. The rules that Drizzle cannot describe live in hand-written SQL migrations, which Drizzle Kit supports: it can [generate empty migration files](https://orm.drizzle.team/docs/kit-custom-migrations) for custom SQL that it does not generate itself.

| Lives in Drizzle TypeScript | Lives in custom SQL migrations |
| --- | --- |
| All 47 tables, columns, defaults, identity keys, generated columns, foreign keys (including composite), unique constraints, indexes, CHECK constraints | Extensions (pg\_trgm, unaccent), schemas, `slug_ok` and `search_key` functions, all triggers, `version_status`, `validate_version`, `lock_version`, `new_version_from`, `publish_recipe_version`, `withdraw_recipe`, `correct_version_text`, the `pub` views and functions, the materialised search view, roles and grants |

Key choices in the TypeScript layer:

- **Identity columns:** `bigint(...).primaryKey().generatedAlwaysAsIdentity()`. Drizzle [describes identity columns](https://orm.drizzle.team/docs/latest-releases/drizzle-orm-v0320) as the recommended way to specify sequences.
- **Lifecycle values:** `text("status", { enum: [...] })` for TypeScript types, plus a `check()` so Postgres enforces them too. Drizzle’s `enum` option on text [does not check runtime values](https://orm.drizzle.team/docs/column-types/pg) on its own, which is why the CHECK is required.
- **Quantities:** `numeric("quantity_min", { precision: 12, scale: 4 })`, read as strings and handled with a decimal library in the application, never as JavaScript floats.
- **Composite foreign keys:** `foreignKey({ columns: [t.variantId, t.dishId], foreignColumns: [variant.id, variant.dishId] })`.
- **Generated name keys:** `text("name_key").generatedAlwaysAs(sql\`content.search\_key(name)\`)\`, so the custom function must be created in an earlier migration.
- **Public reads:** the website never imports the `content` table objects. It declares the `pub` views with `pgView(...).existing()`, which Drizzle Kit [ignores when generating migrations](https://orm.drizzle.team/docs/views), and connects as the read-only role.
- **Schemas:** `pgSchema("content")` for editorial tables, `pgSchema("pub")` for the view declarations.

**Superseded in Phase 2.6B:** the complete schema is `drizzle-schema.ts`, covering all 51 tables. It was type-checked and compared with the SQL design (section B5).

## 7. Constraint and validation matrix

Four layers, from strongest to weakest. A rule goes in the strongest layer that can express it. CHECK constraints only see one row, so every rule that spans tables uses a foreign key, a trigger or a function.

| Rule | Layer | Mechanism | Blocks saving a draft? | Blocks lock or publish? |
| --- | --- | --- | --- | --- |
| Optional variant on a recipe | Constraint | `variant_id` nullable | No | No |
| A recipe’s variant belongs to its dish | Constraint | composite FK `(variant_id, dish_id)` → `variant(id, dish_id)` | Yes | Yes |
| A version belongs to its recipe when published | Constraint | composite FK on `recipe_publication` | — | Yes |
| Ingredient form belongs to its ingredient | Constraint | composite FK `(form_id, ingredient_id)` | Yes | Yes |
| No duplicate culinary identity | Constraint | unique normalised name per dish; per dish for variants | Yes | Yes |
| Similar-looking new names | Service | before creating a dish, show existing names with trigram similarity above 0.6 for the editor to confirm | No (warning) | No |
| Ambiguous alias shared by two ingredients | Deferred constraint trigger | every use of the shared text must be flagged ambiguous with a note | Yes, at commit | Yes |
| Immutable versions | Trigger | `guard_locked_version` and `guard_version_children` reject any change to a locked version or its rows | — | — |
| Audited metadata correction | Function | `correct_version_text` allows only title, intro and overlap note, needs a reason, writes `audit.change_log` | — | — |
| Verification order and history | Trigger | only locked versions; no skipped steps; append-only events | — | Yes |
| Fresh verification after a material change | Data model | status is computed from the events of one version id; `new_version_from` copies content only | — | Yes |
| Draft versus published | Data model | public pages read `recipe_publication`, never the newest version | — | — |
| No accidental draft exposure | Roles and views | the website role can read only the `pub` schema | — | — |
| Publication gate | Trigger | locked, Editorial reviewed or higher, dish published, variant approved and published | — | Yes |
| Lock readiness | Function | `validate_version`: ingredients, steps, yield, times, explained overlaps, scaling range, alternatives with 2+ lines, claims listed | No | Yes |
| Unknown allergen propagation | View | `version_allergen`: contains, contains if optional used, may contain, unknown, does not contain | No | Shown to the editor before publishing |
| Optional and alternative ingredients | Constraint and function | flags on the line; validation of alternative sets | No | Yes |
| Source locator and interview consent | Constraint | `num_nonnulls(url, doi, isbn, archive_ref, interview_ref) >= 1`; consent timestamp for interviews | Yes | Yes |
| Licence fit for production | View | `pub.media` shows only cleared assets whose licence allows commercial use | No | Yes (hidden) |
| Claim assessment documented | Constraint | assessed status needs rationale, editor and time | Yes | Yes |
| Sources read in full before publishing a claim | Editorial validation | check `source.read_status` on every source behind a public claim | No | Yes (publish checklist) |
| Geographical hierarchy has no cycle | Trigger | recursive walk up `contained_in`, serialised with a transaction-scoped advisory lock | Yes | Yes |
| Cultural review is separate | Data model | `cultural_review` has no link to recipe status | — | — |
| Coordinates shown on the map only when checked | View | `pub.map_point` requires `coordinates_verified` | No | Yes (hidden) |

**Why the publication gate is a trigger and not only a function:** the function is the normal path, but the trigger still rejects a direct write to `recipe_publication`, for example from a database console. The editor role also has no direct write permission on that table.

## 8. Recipe publication lifecycle

A recipe has many versions and at most one published version. The public site follows a pointer (`recipe_publication`) to that version; it never looks for “the latest” version. So a new draft can be written, locked and verified while the published version stays live.

### 8.1 States of one version

| State | How it is reached | What can change | Visible to the public |
| --- | --- | --- | --- |
| Draft (unlocked) | `insert` or `new_version_from(previous, change summary)` | everything; incomplete data allowed | No |
| Locked, status Draft | `lock_version` after `validate_version` returns no problems | nothing except the three correctable text fields, through the audited function | No |
| Source verified | a passed `source_verified` event by a named editor | nothing | No |
| Editorial reviewed | a passed `editorial_reviewed` event with its checklist | nothing | Only when the publication pointer names it |
| Kitchen tested | a passed `kitchen_tested` event with its kitchen log | nothing | Same |
| Superseded | another version of the same recipe is published | nothing | No; kept for history |

A failed or revoked event becomes the latest event for its step, so the derived status drops. If the published version drops below Editorial reviewed, `pub.recipe` stops showing it at once, and the editor is expected to withdraw or replace it.

### 8.2 Transactions

| Operation | One transaction contains | Lock taken |
| --- | --- | --- |
| Save draft rows | the inserts and updates the editor made | row locks only |
| Lock a version | validation, then `locked_at` and `locked_by` | row lock on the version |
| Record verification | the event insert, after checking the version is locked and the earlier step passed | share lock on the version |
| Publish or replace | read the current pointer with `FOR UPDATE`; upsert the pointer (the gate trigger checks everything); write `audit.publication_event`; then refresh search in a separate step | row lock on the pointer |
| Withdraw | delete the pointer; write the event | row lock on the pointer |
| Correct metadata | set a transaction-local flag, update one text column, write the audit row | row lock on the version |
| Publish a dish or variant | update its `publication_state` and `published_at`; write the event | row lock |

The search refresh (`REFRESH MATERIALIZED VIEW CONCURRENTLY pub.search_entry`) runs after the publish transaction commits, followed by revalidation of the affected Next.js pages. Until both finish, search and cached pages may show the previous state for a short time; they never show a draft.

### 8.3 Failure scenarios

| Failure | Result | Recovery |
| --- | --- | --- |
| Publish called for an unlocked draft | Trigger rejects; nothing changes | Lock the version first |
| Publish called for a version that is only Source verified | Trigger rejects | Complete the editorial review |
| Two editors publish different versions at once | The second waits on the pointer row lock, then replaces the first; both events are recorded | Review the event log |
| Connection drops mid-publish | The transaction rolls back; the old pointer stays | Retry |
| Search refresh fails after publish | The recipe page is correct; search is stale | Re-run the refresh; a scheduled refresh also catches it |
| A dish is withdrawn while recipes point at it | `pub.recipe` filters on the published dish, so its recipes disappear from public views at once | Re-publish the dish, or withdraw the recipes for a clean record |
| A verification is revoked on the live version | `pub.recipe` hides it immediately | Replace with a re-verified version |
| A locked version contains a mistake in a quantity | It cannot be edited | `new_version_from` with a change summary; verify; publish the new version |

## 9. Search architecture and example queries

V1 search is one materialised view, `pub.search_entry`, built only from the public views. It holds one row per name: a dish name, a variant name, a broader label, an ingredient name or an alias. Each row stores the normalised text (`match_key`), a `simple` full-text vector and flags for ambiguity. Three indexes serve three kinds of match:

| Match | Index | Catches |
| --- | --- | --- |
| Exact normalised name | B-tree on `match_key` | “haldi”, "धनिया", “Kolkata biryani” |
| All words as prefixes | GIN on the `simple` tsvector | “kolk biry”, word order differences |
| Similar spelling | GIN `gin_trgm_ops` on `match_key` | “biriyani”, “calcuta biryani” |

`pub.search(q)` runs all three, keeps the best score per record and returns the record, the name that matched, the match type and any ambiguity note.

### 9.1 Multilingual limits, and what this design does about them

- **No stemming.** The `simple` configuration lower-cases words but does not stem them. That is deliberate: English stemming would damage Hindi and Malayalam words, and Postgres ships no Hindi stemmer. Plural and spelling variants are entered as aliases instead.
- **No automatic transliteration.** “dhaniya” and "धनिया" are linked because an editor entered both as aliases with language codes `hi-Latn` and `hi`. Automatic transliteration is out of scope for V1.
- **Devanagari and pg\_trgm depend on the database locale.** pg\_trgm decides what counts as a letter from the database’s character-type setting, and a PostgreSQL core developer explains that [in C locale only basic ASCII letters and digits](https://www.postgresql.org/message-id/14274.1274968540%40sss.pgh.pa.us) are treated as word characters. A Neon community answer states that a Neon database is [created with the C locale by default](https://www.answeroverflow.com/m/1270286872664473600).
- **Measured locally (PostgreSQL 16.15, disposable database):**

| Database character type | Trigrams for "धनिया" | similarity("धनिया", "धनियाँ") | Full-text vector for Devanagari |
| --- | --- | --- | --- |
| C | none | 0 | works |
| C, with an ICU collation | none | 0 | works |
| C.UTF-8 | 6 trigrams | 0.625 | works |

So exact and full-text matches on Devanagari work in any locale, but typo-tolerant matching on Devanagari needs a UTF-8 character type. **Plan:** in Phase 2.7, create the Dishverse database on a Neon branch with a UTF-8 character type and run `SELECT show_trgm('धनिया')` before anything else. If Neon does not allow it, Devanagari keeps exact and word matching, and typo tolerance for Hindi comes from the romanised aliases, which are Latin script and unaffected.

### 9.2 Example queries (run against synthetic fixtures)

```sql
SELECT kind, slug, matched_text, is_ambiguous, match_type, round(score::numeric, 3)
  FROM pub.search('biriyani', 4);
```

| Query | Top result | Matched text | Match | Score | Notes |
| --- | --- | --- | --- | --- | --- |
| biriyani | dish: biryani | biriyani | exact | 1.000 | Spelling alias. Without it, trigram similarity to “biryani” was 0.545 |
| haldi | ingredient: turmeric | haldi | exact | 1.000 | Romanised Hindi alias |
| हल्दी | ingredient: turmeric | हल्दी | exact | 1.000 | Devanagari alias |
| धनिया | ingredient: coriander leaves **and** coriander seed | धनिया | exact | 1.000 each | Both flagged ambiguous: the page asks “leaf or seed?” |
| Kolkata biryani | variant: kolkata | Kolkata biryani | exact | 1.000 |  |
| calcuta biryani | variant: kolkata | Calcutta biryani | similar | 0.833 | Typo against an alternative name |
| seeraga samba | ingredient: seeraga samba rice | Seeraga samba rice | similar | 0.722 | Also found by the word-prefix match |
| dalchini | ingredient: cassia | dalchini | exact | 1.000 | Flagged ambiguous; cinnamon is not returned because no published record uses it |
| Malabar biryani | variant: thalassery | Malabar biryani | exact | 1.000 | Broader label, flagged, no page of its own |
| memoni | nothing | — | — | — | Provisional variant is not in the index |

**Measured problem to tune in Phase 2.7:** at the default similarity threshold of 0.3, “Kolkata biryani” also returned the other variants at 0.33 to 0.36, because they share the word “biryani”. Two options: raise the threshold for multi-word queries, or rank trigram-only matches below any exact or word match. This needs real data, not the 20-row fixture.

## 10. Comparison query design

Comparison has two separate layers, and the page must label them separately, as Phase 2.5 required:

- **Typical characteristics** of each variant come from `variant_characteristic`, each backed by a claim with an editor-assigned status.
- **Recipe-specific facts** come from the published versions of Dishverse’s own recipes.

No score, ranking or flavour number is calculated anywhere.

### 10.1 Characteristics side by side

`pub.compare_characteristics(dish, variants[])` takes every aspect that any chosen variant has, crosses it with every chosen variant, and fills gaps explicitly. Result on the synthetic fixtures for Thalassery against Ambur:

| Aspect | Variant | Value | Typicality | Evidence |
| --- | --- | --- | --- | --- |
| distinctive addition | thalassery | Cashews and raisins | disputed | disputed (C9025) |
| distinctive addition | ambur | No source found | missing | missing |
| rice | thalassery | Kaima or jeerakasala, short grain | typical | verified (C9020) |
| rice | ambur | Seeraga samba, short grain | typical | verified (C9028) |

The page shows “No source found” and “Sources disagree” as words, never as a blank cell.

### 10.2 Ingredients of two or three published recipes

`pub.compare_recipe_ingredients(recipes[])` returns, for every eaten ingredient in any of the chosen recipes, its presence in each (present, optional, related ingredient used, absent) and one comparison state per ingredient:

- **exact:** the same canonical ingredient is in every recipe (forms may differ);
- **related:** every recipe has it or an ingredient linked to it in `ingredient_relation`;
- **different:** otherwise.

Result for two synthetic published fixtures (Thalassery and Ambur), abridged:

| Ingredient | Thalassery | Ambur | State |
| --- | --- | --- | --- |
| Yoghurt | present | present | exact |
| Jeerakasala rice | present | related ingredient used | related |
| Seeraga samba rice | related ingredient used | present | related |
| Cashew nuts | optional | absent | different |
| Chicken | present | absent | different |

Lines marked `not_eaten_contact`, such as a dough seal, are left out of the comparison but still count for allergens.

### 10.3 Cost

Both functions read a handful of variants and at most three recipe versions, each with about 15 to 40 ingredient lines. They touch tens of rows through indexed foreign keys, so their cost does not grow with the size of the catalogue.

## 11. Geographic query design

### 11.1 Queries

- **Dishes for a region:** `pub.dishes_for_place(place)` walks down `contained_in` links with a recursive query, adds places linked by `overlaps` or `historically_related_to`, and returns each association with its role and the claim’s evidence and historical status. On the fixtures, “India” returns Thalassery and Ambur (traditional areas, verified) and Kolkata (origin claim, disputed and contested).
- **Several associations:** a variant can have any number of rows in `culinary_association`; the query returns them all, each with its own role.
- **Historical and modern regions:** both are rows in `place`, flagged `is_historical`, joined by `historically_related_to` or `overlaps`, never merged.
- **Cross-border areas:** Bengal overlaps West Bengal and Bangladesh; the link carries no claim that either contains the other.
- **Contested origins:** an `origin_claim` association points at a claim whose status is shown on the map, for example “disputed”.
- **Boundary changes:** `place_link` has `valid_from_year` and `valid_to_year`, so Ambur can be inside Vellore district until 2019 and Tirupattur district from 2019.
- **Map pins:** `pub.map_point` returns only places with checked coordinates and published subjects.

**A design point found in testing:** asking for “Bengal” returned nothing, because Kolkata is linked to West Bengal, and “overlaps” deliberately does not imply containment. If Kolkata biryani should appear under historical Bengal, an editor adds an explicit link (Kolkata historically related to Bengal) with its evidence. The query will not guess it.

### 11.2 Is PostGIS needed for V1?

**No.** Neon does support PostGIS, but no V1 requirement needs a spatial operation:

| Map need | Without PostGIS |
| --- | --- |
| Pins for places | latitude and longitude columns |
| Pins in the visible map area | `lat BETWEEN ... AND lng BETWEEN ...` on the (lat, lng) index |
| Dishes in a region | the place hierarchy, not geometry |
| Region outlines | not in V1 scope |

Revisit only if Dishverse needs region polygons, “near me” distance search, or automatic point-in-region assignment. Adding PostGIS later is one extension plus a new geometry column; nothing in this design blocks it.

## 12. Indexing and performance plan

**Measured:** only correctness. The 39 checks in section 16 passed on a disposable PostgreSQL 16 database with synthetic fixtures. **No timing was measured**, and none is reported: query plans on a few dozen rows say nothing about production behaviour.

**Estimated** row counts and behaviour at three scales:

|  | 30 dishes, \~100 recipes | 1,000 dishes, \~5,000 recipes | 10,000 dishes, \~50,000 recipes |
| --- | --- | --- | --- |
| Recipe versions | \~200 | \~10,000 | \~100,000 |
| Ingredient lines (\~25 per version) | \~5,000 | \~250,000 | \~2.5 million |
| Search entries | \~3,000 | \~50,000 | \~500,000 |
| Audit rows | thousands | about 1 million | 10 million or more |
| Expected behaviour | everything fits in memory; any plan is fast | indexed lookups stay fast; whole-view computations start to matter | needs the cached derivations below and audit archiving |

### 12.1 Query patterns and their indexes

| Pattern | Index |
| --- | --- |
| Page by slug (dish, variant, recipe) | unique slug indexes |
| Variants of a dish; recipes of a dish or variant | `variant (dish_id, ...)` uniques; `recipe (dish_id)`, `recipe (variant_id)` |
| Lines and steps of a version | `recipe_ingredient (version_id)`; `recipe_step (version_id, position)` unique |
| Recipes using an ingredient | `recipe_ingredient (ingredient_id)` |
| Latest verification per step | `verification_event (version_id, step, performed_at DESC)` |
| Claims for a page | `claim (dish_id)`, `claim (variant_id)` |
| Places in a hierarchy | `place_link (to_place_id, link_type)` |
| Associations by place or community | indexes on each foreign key of `culinary_association` |
| Map viewport | partial index on `place (lat, lng)` |
| Search | B-tree on `match_key`, GIN on the tsvector, GIN trigram on `match_key` |

### 12.2 What changes as the catalogue grows

1. **Cache derived facts at lock time.** A locked version can never change, so its derived allergens and diet can be computed once and stored in a small table at lock. The views in this design compute them on the fly, which is fine at the first scale but wasteful at the second.
2. **Cache the published version’s status.** `pub.recipe` calls `version_status()` per row. Beyond a few thousand recipes, a status table maintained by a trigger on `verification_event` replaces the call.
3. **Search refresh.** Rebuilding the whole materialised view after each publication is fine at the first two scales. At the third, replace it with a search table updated per record inside the publish transaction.
4. **Audit archiving.** Partition or archive `audit.change_log` by year once it passes a few million rows.

### 12.3 Application side

- **Caching:** public pages are statically generated and revalidated when something is published, so most visits never reach the database.
- **Pagination:** keyset pagination (for example `WHERE (name_key, id) > (last_key, last_id) ORDER BY name_key, id LIMIT 24`), never large offsets.
- **Connections:** the website uses Neon’s pooled connection string. Neon runs PgBouncer in transaction mode and accepts [up to 10,000 client connections](https://neon.com/docs/connect/connection-pooling.md); session features such as `SET` and SQL-level `PREPARE` [do not work on pooled connections](https://neon.com/docs/manage/connection-pooling). This design avoids session state on the website path: the only setting it uses is transaction-local (`set_config(..., true)`), on the editorial path.

## 13. Security and operational plan

### 13.1 Roles

| Role | Can | Cannot | Connects through |
| --- | --- | --- | --- |
| `dv_owner` (no login) | own every object; run migrations | — | a login role `dv_migrator`, direct connection only |
| `dv_editor` (no login) | read and write `content`; run editorial functions; read `audit` | write `recipe_publication` directly; change audit history; run DDL | a login role for editorial scripts |
| `dv_web_reader` (no login) | read the `pub` views and run the `pub` functions | see the `content` schema at all (checked: T40) | a login role for the website, pooled connection |

The publish, withdraw, correction and audit functions are `SECURITY DEFINER` with a fixed `search_path`, so they can write history that the editor role cannot touch directly. Roles made in the Neon Console [join `neon_superuser`](https://neon.com/docs/manage/database-access.md), so these application roles must be created with SQL, as Neon’s own guidance on least privilege recommends.

### 13.2 Environment variables

| Variable | Used by | Connection | Where it lives |
| --- | --- | --- | --- |
| `DATABASE_URL_WEB` | Next.js server code | pooled, `dv_web_reader` login | Vercel environment variables (per environment) |
| `DATABASE_URL_EDITOR` | local editorial scripts | direct or pooled, editor login | local `.env.local`, never committed |
| `DATABASE_URL_MIGRATE` | migration job | direct, `dv_migrator` | GitHub Actions secret for the migration workflow only |

None of these may carry the `NEXT_PUBLIC_` prefix, so they can never reach the browser. `.env*` files are listed in `.gitignore` (Part A).

### 13.3 Environment isolation

| Environment | Database | Data |
| --- | --- | --- |
| Local and CI tests | a disposable PostgreSQL in Docker or a GitHub Actions service container | synthetic fixtures only |
| Development | a Neon branch `dev` | synthetic fixtures and draft content |
| Production | the Neon `main` branch | real content |
| Before each production migration | a new Neon branch from `main` as a restore point | copy of production |

### 13.4 Backup and recovery

- **Instant restore:** on the Free plan, Neon keeps a [6-hour history window, capped at 1 GB](https://neon.com/docs/introduction/history-window) of changes. Paid plans allow up to 7 or 30 days.
- **Snapshots:** the Free plan includes [1 manual snapshot](https://neon.com/faqs/postgres-tools-point-in-time-recovery); take one before each production migration.
- **Logical backup:** a scheduled `pg_dump` over the direct connection, because `pg_dump` [relies on `SET` and must not use the pooler](https://neon.com/docs/manage/connection-pooling). The dump must go to private storage. **It must not be an Actions artifact of this public repository**, where draft content would be exposed. The storage location is an open decision (section 17).
- **Restore drill:** once per phase, restore the latest dump into a scratch branch and run the test suite against it.

### 13.5 Auditability

`verification_event`, `audit.publication_event` and `audit.change_log` are append-only by trigger. Every editorial row change is logged with old and new values. The owner role can still bypass triggers, which is accepted: it is used only by migrations, and migrations are reviewed in Git.

## 14. Migration strategy

1. **Order of the first migrations:** `0000` extensions, schemas and helper functions (custom); `0001` tables, keys, checks and indexes (generated by Drizzle Kit from the TypeScript schema); `0002` triggers and rule functions (custom); `0003` public views, functions and the search view (custom); `0004` roles and grants (custom, no passwords).
2. **Generate, then read.** Every generated migration is read before it is applied. Renames are confirmed by hand, because a rename misread as drop-and-create loses data.
3. **Apply to a branch first.** Apply to the Neon `dev` branch over the direct connection, run the full test suite, then apply to production after a snapshot.
4. **Forward only.** This design writes no automatic down migrations. A mistake is fixed by a new migration. A broken production migration is recovered by restoring the snapshot or branching from the instant-restore window, accepting that writes after that point are lost and must be replayed from the audit log.
5. **Breaking changes use expand and contract:** add the new column or table, backfill, switch readers, then remove the old one in a later migration.
6. **Operations that cannot run in a transaction,** such as `CREATE INDEX CONCURRENTLY`, go in their own migration and run over the direct connection; the pooler [does not support them](https://neon.com/docs/manage/connection-pooling).
7. **Views depend on tables.** A migration that changes a table used by a `pub` view recreates the view in the same migration.
8. **Seed data** for vocabularies (units, allergens, licences) is a custom migration; fixtures for tests are never applied to production.

## 15. Biryani validation walkthrough

The Phase 2.5 records were loaded as synthetic fixtures: real culinary names from Dishverse’s own research, with invented sources (S9001 to S9006, example.org addresses), invented editors and invented quantities. Nothing was copied from a restricted source.

| Case from Phase 2.5 | How the model holds it | Checked by |
| --- | --- | --- |
| Five accepted identities, one provisional | Five `variant` rows with identity `approved`; Memoni `provisional` with criterion 3 recorded as `unresolved`. A CHECK stops Memoni being published; the public views, search and map never show it | T05, T24, T35 |
| Malabar and Thalassery are not synonyms | `broader_label` “Malabar biryani” with Thalassery as a member. Search for “Malabar biryani” leads to Thalassery and flags the label | T36 |
| Disputed Thalassery garnish | A `variant_characteristic` (distinctive addition, `disputed`) backed by claim C9025 with status `disputed`. In the recipe, cashews and raisins are optional lines | T38, T25 |
| Different rice varieties | Basmati, jeerakasala and seeraga samba are three ingredients. Jeerakasala and seeraga samba are linked as `related`, never merged | comparison in section 10.2 |
| Composite spice blends | Garam masala is a composite with an undeclared make-up and an incomplete allergen profile; a declared house blend lists its components | T26 |
| Optional ingredients | `is_optional` lines; allergens shown as “contains if optional used” | T25 |
| Dough seal (eaten or not) | Wheat flour line with role `not_eaten_contact`: it counts as “may contain”, not “contains” | design; view logic |
| Competing historical claims | Claim C9018 (potato added to save money): `disputed`, historical `contested`, with supporting and contradicting evidence | fixture |
| Source independence | The two articles quoting the same descendant share one `claim_evidence_group`, so they count once | fixture |
| Unsupported legend | Claim C9004 (Mumtaz Mahal): `unsupported`, evidence marked `repeats_legend` | fixture |
| Historical regions | Malabar and Bengal are historical regions linked by `overlaps`; Awadh by `historically_related_to` | T30, section 11 |
| Boundary change | Ambur inside Vellore district until 2019 and Tirupattur district from 2019, both recorded | fixture |
| Recipe versions and verification | Thalassery v1 locked, Source verified (synthetic), then v2 created from it: v2 starts as an unlocked Draft with no inherited status, while v1 stays published | T10–T19, T22 |
| Ambiguous Hindi names | "धनिया" and “dhaniya” map to both coriander leaf and seed, flagged; “dalchini” to cinnamon and cassia | T06, T07, section 9 |
| Incomplete draft | The Ambur draft saves with only a title and yield; validation lists five gaps and blocks locking | T08, T09 |

**What the fixtures do not claim:** the synthetic verification events and publication exist only to exercise the rules. In the real Phase 2.5 records, all six recipes remain Draft and none is published.

**One gap found:** the model has no place for a recipe’s “typical side dishes” (mirchi ka salan, brinjal curry) except as a variant characteristic with aspect `accompaniment`. That is enough for V1; a link from a recipe to a side-dish recipe is left for later.

## 16. Proposed automated database test cases

**Superseded in Phase 2.6B:** the suite now has 154 regression checks run as the real roles and 5 concurrency checks, and it exits non-zero on any failure (`test-results.txt`). The original 39 checks are kept where still valid; T25 changed intentionally (section B6).

| Area | Checks | What they prove |
| --- | --- | --- |
| Identity | T01 variant must belong to the recipe’s dish · T03 recipe without a variant is allowed · T04 duplicate dish name rejected · T05 provisional variant cannot be published | composite FK, optional variant, normalised uniqueness |
| Aliases | T06 shared alias must be ambiguous everywhere · T07 one Devanagari alias can map to two flagged ingredients | deferred constraint trigger |
| Drafts and locking | T08 incomplete draft saves and lists gaps · T09 it cannot lock · T10 complete draft locks | draft vs publish separation |
| Immutability | T11 quantity change rejected · T12 time change rejected · T13 audited text correction allowed · T14 material column refused by the correction path | locked versions |
| Verification | T15 drafts cannot be verified · T16 steps cannot be skipped · T17 status is derived · T18 history is append-only · T19 new version starts at Draft, nothing inherited | status rules |
| Publication | T20 Source verified is not enough · T21 unpublished dish blocks recipe · T22 public view keeps v1 while v2 is a draft · T23 direct pointer write to a draft rejected · T24 provisional variant absent | gate and pointer |
| Allergens | T25 optional cashew → “contains if optional used” · T26 undeclared blend → “unknown”, never “free from” · T27 dairy → “contains milk” | propagation |
| Geography | T28 containment cycle rejected · T29 self link rejected · T30 region query walks the hierarchy | cycle prevention |
| Sources and claims | T31 source needs a locator · T32 interview needs consent · T33 assessed claim needs a rationale | evidence rules |
| Search and comparison | T34 “biriyani” finds biryani · T35 provisional variant not searchable · T36 broader label flagged · T37 missing data explicit · T38 disputed data labelled | public surfaces |
| Roles | T39 role switch · T40 website role cannot read drafts | least privilege |

**To add in Phase 2.7**, once the real migrations exist:

1. Withdraw and replace recorded in `publication_event`, with the previous version id.
2. A revoked verification on the live version hides it from `pub.recipe`.
3. Alternative set with one line blocks locking.
4. Recipe-result photo shown only when its version is kitchen tested and published.
5. Non-commercial licence never appears in `pub.media`.
6. Two concurrent publishes: both events recorded, last one wins.
7. Concurrent place links that would together form a cycle: one is rejected.
8. Search on a Neon branch: the Devanagari trigram check from section 9.
9. Every `pub` view queried as the website role returns no row whose dish, variant or recipe is unpublished (a sweep over all views).

## 17. Risks, trade-offs and unresolved decisions

### 17.1 Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Neon database locale blocks Devanagari typo search | Medium (reported, not yet checked on Neon) | Medium | First check in Phase 2.7; romanised aliases as fallback |
| Logic in triggers is invisible to someone reading only TypeScript | High | Medium | Triggers live in named custom migrations; every rule has a test |
| Drizzle Kit misreads a rename as drop and recreate | Medium | High | Read every generated migration; apply to a branch first |
| Materialised search view goes stale after a failed refresh | Low | Low | Retry plus a scheduled refresh |
| Derived views become slow as content grows | Low before \~1,000 dishes | Medium | Cache allergens, diet and status at lock (section 12.2) |
| Free plan restore window (6 hours) misses a late-noticed mistake | Medium | Medium | Snapshot before migrations; scheduled `pg_dump` to private storage |
| Owner role bypasses audit triggers | Low | Medium | Owner used only by reviewed migrations |
| 47 tables feel heavy for a solo developer | Medium | Medium | Six domains; most tables are small vocabularies or link tables; nothing exists only for a speculative feature |

### 17.2 Trade-offs accepted

- **Text plus CHECK instead of Postgres enums:** slightly less self-documenting, much easier to change.
- **Views compute derived data:** simple and always correct now; caching later.
- **Editor names instead of accounts:** honest attribution with no authentication system in V1.
- **No automatic transliteration:** editors type each romanised alias; accurate but manual.
- **Whole-view search refresh:** simple at V1 size; replaced at large scale.

### 17.3 Unresolved decisions for Amisha

1. **Where private backups are stored** (a private repository, or cloud storage). Not in this public repository.
2. **How editorial writes happen in V1** without user accounts: local scripts against `DATABASE_URL_EDITOR`, or a database GUI with the editor login. Proposed: local scripts that call the SQL functions.
3. **Search threshold tuning** for multi-word queries, once real content exists.
4. **Whether “vegetarian” on public pages includes egg.** The model reports both; the wording is a product decision.
5. **Whether ingredient entries are searchable on their own** before an ingredient page exists. Proposed: only when used in a published recipe or a public variant characteristic, as now.
6. **Default Postgres version on the Neon project** (16, 17 or 18). Proposed: the newest version Neon marks stable, checked when the project is created.

## 18. Recommended Phase 2.7 implementation plan

Phase 2.7 builds the biryani vertical slice. Proposed order, each step reviewed before the next, nothing started until approved:

1. **Neon check (half a day):** create the Neon project and a `dev` branch; create the database with a UTF-8 character type if allowed; run `SELECT show_trgm('धनिया')`. Decide the search fallback from the result.
2. **Project setup:** Next.js App Router with TypeScript, Drizzle and Drizzle Kit, a test runner, and a GitHub Actions workflow that starts a PostgreSQL service container. No production deploy.
3. **Migrations 0000 to 0004** from the design files, applied to a disposable local database and then to `dev`.
4. **Database tests in CI:** the 39 checks from this phase plus the nine in section 16, all against synthetic fixtures.
5. **Editorial scripts:** typed scripts to create drafts, lock, verify, publish and withdraw, calling the SQL functions.
6. **Load the biryani research as Draft records:** dish, five variants and Memoni (provisional), places, communities, claims and sources with their real statuses, and the six recipe drafts. Nothing is published, because nothing has reached Editorial reviewed.
7. **Read-only pages on `dev`:** dish page, variant comparison, map and search, reading only the `pub` views. With no published content they will be empty in production; a clearly labelled synthetic dataset on `dev` shows the layout.
8. **Review gate** before any production deployment.

**Estimate (planning only, not measured):** about 60 to 90 hours for steps 1 to 7, for one developer new to Drizzle. The range is wide because the Neon locale result and the editorial tooling depth are not yet known.

## 19. Repository foundation (Part A)

**Status: prepared, not applied.** Access to `~/projects/dishverse` was requested three times on 22 December 2026 and none of the prompts was approved, so the local repository has not been inspected: its path, branch, Git status, remote and existing files are still unverified. Nothing on Amisha’s computer was read or changed.

What was done instead, in a fresh clone of the public remote in a private cloud workspace:

- The remote github.com/amishasharma2220/dishverse exists, on branch `main`, with no commits.
- The approved documentation set was rebuilt from the current working documents: 17 new files, nothing overwritten, nothing committed.
- **New files:** `.gitignore` (secrets, `.env*`, dumps, build output), `CONTRIBUTING.md` (fact corrections, no copied text, approval-gated work), `SECURITY.md` (private reporting, secret handling).
- **Updated with the latest decisions:** master specification, roadmap, decision log (now 44 entries), README and policies.
- **Status statements reconciled:** Phase 2.4 approved and closed; Phase 2.5 conditionally approved for engineering; Phase 2.6 approved for design only.
- **Safety review:** no secrets, email addresses, phone numbers, identity numbers or university details; no mention of the tools used to prepare the documents; no private document links; two verbatim third-party recipe excerpts and all competitor screenshots kept out.

Once access is granted, the remaining steps are: inspect the folder read-only; confirm the remote; copy the files only where no file of the same name exists; show `git status` and the diff. No commit, push, merge, deployment or visibility change without separate approval.

The Phase 2.6 report and design files are **not** in the repository set, because this phase is still under review.

## 20. Sources

Official documentation and primary references consulted on 22 December 2026:

- Neon: [Connection pooling](https://neon.com/docs/manage/connection-pooling), [Connection pooling reference](https://neon.com/docs/connect/connection-pooling.md), [History window](https://neon.com/docs/introduction/history-window), [Point-in-time recovery and snapshots](https://neon.com/faqs/postgres-tools-point-in-time-recovery), [Database access and roles](https://neon.com/docs/manage/database-access.md), [Supported extensions](https://neon.com/docs/extensions/pg-extensions), [Postgres compatibility](https://neon.tech/docs/reference/compatibility)
- Drizzle: [Custom migrations](https://orm.drizzle.team/docs/kit-custom-migrations), [Views](https://orm.drizzle.team/docs/views), [PostgreSQL column types](https://orm.drizzle.team/docs/column-types/pg), [Indexes and constraints](https://orm.drizzle.team/docs/indexes-constraints), [v0.32.0 release notes (identity and generated columns)](https://orm.drizzle.team/docs/latest-releases/drizzle-orm-v0320)
- PostgreSQL: [Text search tables and indexes](https://www.postgresql.org/docs/19/textsearch-tables.html), [Locale support](https://www.postgresql.org/docs/18/locale.html), [pg\_trgm and locale, mailing list](https://www.postgresql.org/message-id/14274.1274968540%40sss.pgh.pa.us)
- Community: [Neon default locale, community answer](https://www.answeroverflow.com/m/1270286872664473600) (not official; to be checked on Neon in Phase 2.7)

**Measured in this phase:** schema load, 39 rule checks and the search, comparison and geography examples, on a disposable local PostgreSQL 16.15 database with synthetic fixtures. **Not measured:** any timing, and anything on Neon.
