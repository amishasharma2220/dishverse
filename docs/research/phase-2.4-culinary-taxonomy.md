# Dishverse — Phase 2.4: Culinary Taxonomy and Launch Collection Planning

*A world of flavours. A universe of recipes.*

Dec 18, 2026 · Amisha

> Repository copy, exported 22 December 2026. Status: approved and closed 22 December 2026.

Conceptual model only. The physical database schema belongs to Phase 2.6.

> **Status: approved and closed on 22 December 2026, after ten corrections and five final corrections applied in this report.**
>
> The taxonomy, the optional variant level, many-to-many families, typed relationships, sourced origin claims and the verification model are approved. The 10-dish release is provisionally approved, and the 30 dishes are approved as a working editorial backlog. The corrections:
>
> 1. Ramen classification axes.
> 2. Unresolved identities instead of assumed aliases.
> 3. Immutable recipe versions with an audit log.
> 4. Four kinds of geographic link.
> 5. Three ingredient comparison states.
> 6. Unknown allergen status.
> 7. Evidence-based decisions for broad words.
> 8. Separate rules for saving a draft and for publishing.
> 9. Source rules reconciled with Phase 2.3.
> 10. TasteAtlas wording in the master specification.
>
> Five final corrections, also applied on 22 December 2026: the remaining example that treated ceebu jën as another name for jollof was replaced; Malabar and Arcot are recorded as broader labels, separate from Thalassery and Ambur; the collection status above is used throughout; this status matches the master specification; and a materially changed recipe version is verified afresh, inheriting no earlier status.

## Executive summary

**Recommendation: go to Phase 2.5 (biryani research), with conditions.** The approved hierarchy (dish family → dish → regional variant → recipe) held up against all twelve stress-test dishes once five refinements were added. The V1 scope is unchanged.

- **The model:** 23 entities are defined, each with identity rules and edge cases, and split between V1 and future work.
  - The regional variant level is optional.
  - Families are many-to-many and are never cooked or compared.
  - Recipe versions carry the verification statuses.
  - Origins are sourced claims with a status (established, widely held, contested, disputed), never a single “country of origin” field.
- **Variants versus variations:** a version becomes a regional variant only if it passes a four-part test: a place or community name, documented differences, recognition by that community, and the same dish. Protein choices, diet adaptations, cooking methods, household recipes and fusion are modelled separately. For biryani, Kolkata and Hyderabadi are variants; chicken and mutton are recipe choices.
- **The stress test added five refinements:**
  - separate classification axes (ramen broth, seasoning and noodles; laksa broth);
  - a rule for two dishes sharing one name (Bolivian salteña vs empanada salteña);
  - an identity\_unresolved link for names such as payasam, payesh and ceebu jën;
  - evidence-based identity decisions for broad words such as curry and kebab;
  - nested areas. Dal and flatbread need a cultural review before they can be modelled.
- **Ingredients** are linked to a canonical ingredient and its form. Synonyms (coriander leaves = cilantro = dhania) are aliases, while different forms (coriander seed, ground cumin, turmeric powder) stay separate. There is no NLP parser and no nutrition engine in V1.
- **Comparison** sets sourced “typical” characteristics apart from facts calculated from one recipe, and covers regional variants of the same dish only.
- **Initial release of 10 dishes across 7 macro-regions:** biryani, kheer, momo, ramen, pho, pizza, falafel, jollof rice, empanadas and arroz con leche. That is about 27 to 36 recipes and about 295 hours of content work.
- **Complete V1 collection of 30 dishes, about 71 to 97 recipes.** South Asia is 37%, Africa 13%, and Europe with North America 10%. Oceania is planned for the first expansion with community partners. Content work is about 816 hours.
- **Deferred** with reasons: curry, generic dal, paratha, the kebab family, lasagna, bread pudding, tacos, fried rice, paella and others.
- **22 validation rules, each with separate draft and publish behaviour,** block duplicate dishes, conflicting aliases, unsupported variants, protein “variants”, invalid ingredient links, unsupported origin claims, restricted data and false Kitchen tested labels.

The Phase 2.3 amendments were applied to the Phase 2.3 report and the master specification before this phase began. The master specification records Phase 2.4 as approved and closed on 22 December 2026, with the collection status given at the top of this report.

## Culinary glossary

These are the words Dishverse uses, with one meaning each. Entities are defined in full in the next section.

| Term | Meaning in Dishverse | Example |
| --- | --- | --- |
| **Dish family** | A group of distinct dishes that share a core idea, technique or structure. A family is never cooked; it organises | Rice pudding family: kheer, arroz con leche, sütlaç |
| **Dish** | A named preparation with its own culinary identity, recognised by the people who cook it | Biryani; arroz con leche; ramen |
| **Regional variant** | A recognised, place- or community-bound version of one dish, with documented differences | Kolkata biryani; Sapporo miso ramen |
| **Recipe** | One cookable set of ingredients and steps for a dish or a variant, written by Dishverse | “Kolkata mutton biryani, serves 6” |
| **Recipe version** | A dated, immutable snapshot of a recipe. A changed quantity or step creates a new version | Version 3, after kitchen-test fixes |
| **Recipe choice** | An option inside a recipe that does not create a new culinary identity, such as the protein or a garnish | Chicken or mutton in Hyderabadi biryani |
| **Adaptation** | A recipe changed for a reason outside tradition: diet, allergy, equipment or availability. Always labelled | Vegan jollof; pressure-cooker biryani |
| **Typical characteristic** | A sourced statement about what a variant usually contains or how it is usually made | “Potato is characteristic of Kolkata biryani” |
| **Calculated fact** | A value computed from one specific recipe version | “This recipe uses 3 potatoes; 95 minutes” |
| **Canonical ingredient** | The one identity for an ingredient, independent of language, form or brand | Coriander (the plant *Coriandrum sativum*) |
| **Ingredient form** | A physical form of an ingredient that changes how it behaves, sold or kept as such | Coriander leaves; coriander seed; ground coriander |
| **Preparation state** | What the cook does to an ingredient in this recipe | Finely sliced; soaked 30 minutes |
| **Alias** | Another name for the same ingredient-and-form or dish, in any language or script | Dhania, cilantro (for coriander leaves) |
| **Cuisine** | A cooking tradition associated with a place, people or both. Not the same as a country | Awadhi; Hakka; Peranakan; Tex-Mex |
| **Geographic area** | A place at any level, current or historical, including cross-border regions | Hyderabad; Bengal; Senegambia; Awadh |
| **Cultural community** | A group defined by language, ethnicity, religion, shared place of origin or diaspora, with its own food practice | Newar; Memon; Peranakan; Lebanese Mexicans |
| **Origin claim** | A sourced statement that a dish came from somewhere, with a confidence and status | “Jollof traces to the Wolof of Senegambia”: widely held |
| **Contested** | Credible sources disagree, and Dishverse presents each claim without picking a winner | Falafel origin; momo origin |
| **Source verified, Editorial reviewed, Kitchen tested** | The approved recipe verification statuses, with Draft | See the Phase 2.3 workflow |
| **Cultural review** | A separate record of whether someone with lived knowledge of the cuisine reviewed it | Not reviewed / community member / subject expert |

## Conceptual entity definitions

“V1” means the entity must exist in the V1 model. “V1 (light)” means it exists but holds only a controlled list or a few fields. “Future” means the model leaves room for it, but V1 does not build it.

### Culinary identity

| Entity | Definition | Identity rule | Main relationships | Example | Edge cases | Scope |
| --- | --- | --- | --- | --- | --- | --- |
| **Dish family** | An organising group of distinct dishes sharing a core idea or structure | Unique English slug plus a definition. A family is created only when it holds two or more distinct dishes | Has many dishes; a dish may belong to several families | Rice pudding; Noodle soup; Dumplings; Pilaf | “Curry” is not a family (see stress test). A dish can sit in two families: momo is a dumpling and a Himalayan snack | V1 |
| **Dish** | A named preparation with its own culinary identity | One record per identity, not per name: aliases point to it. Duplicate test on native name, transliterations and Wikidata ID | Belongs to families; has variants, recipes, aliases, origin claims, typed links to other dishes | Biryani; pulao; jollof rice | Two dishes can share a name (Bolivian salteña vs the Argentine empanada salteña); one dish can have several spellings (biryani, biriyani, briyani) | V1 |
| **Regional variant** | A recognised, place- or community-bound version of one dish | Belongs to exactly one dish. Needs a named area or community and at least two independent sources showing it is a recognised version | Area, community, typical characteristics, recipes | Kolkata biryani; Hakata ramen; Ghanaian jollof | A dish may have no named variants. A variant may be named after a community, not a place (Memoni biryani) | V1 |
| **Recipe** | One cookable formulation written by Dishverse | Belongs to one dish, and to zero or one variant. Declares its recipe choices and any adaptation | Versions, ingredients, steps, techniques, equipment, sources, verification, media | “Hyderabadi kacchi biryani with mutton” | A recipe of a dish with no variant links straight to the dish | V1 |
| **Recipe version** | An immutable snapshot of a recipe | Immutable once saved (corrected). Any material change creates a new version: ingredients, quantities, servings, temperatures, times or instructions. Non-material metadata corrections (a typo in a note, a tag, an image credit) are allowed in place, but each is recorded in an audit log with who, when, what and why. A materially changed version starts at Draft and is verified afresh; it never inherits the earlier version’s verification status, editorial review, kitchen test or cultural review | Verification records attach to a version | v1 Draft, v2 Editorial reviewed, v3 Kitchen tested | Kitchen tested belongs to one version only | V1 |
| **Cuisine** | A cooking tradition tied to a place, a people or both | Unique name plus a scope note. Never assumed to equal a modern country | Areas, communities, parent cuisines | Awadhi; Bengali; Peranakan; Tex-Mex | A cuisine can span countries (Punjabi: India and Pakistan) or sit inside one city (Hakata) | V1 |
| **Geographic area** | Any place: continent, country, state or province, city, historical region, cross-border cultural region | Typed, with validity dates for historical areas, and a Wikidata ID where one exists | Part-of hierarchy (more than one parent allowed) | Bengal (historical, cross-border); Awadh; Senegambia | Boundaries are not needed in V1, only points or areas on the map | V1 |
| **Cultural community** | A group with a shared food practice: linguistic, ethnic, religious or diaspora | Name as the community uses it, plus a scope note | Areas where present; cuisines; dishes and variants | Newar; Memon; Peranakan; Lebanese Mexicans | Communities are never inferred from religion or caste; only recorded when sources link them to the dish | V1 (light) |

### Ingredients and technique

| Entity | Definition | Identity rule | Main relationships | Example | Edge cases | Scope |
| --- | --- | --- | --- | --- | --- | --- |
| **Ingredient** | The canonical identity of a food item | One per distinct food, linked to FoodOn and Wikidata IDs where they exist | Forms, aliases, allergens, dietary flags, parent ingredient | Coriander; cumin; turmeric; rice | Spice blends are ingredients with a composition (garam masala) | V1 |
| **Ingredient form** | A physical form that behaves differently in cooking or shopping | Belongs to one ingredient; has its own density and unit rules | Aliases; substitution notes later | Coriander leaves vs coriander seed; fresh vs ground turmeric | When forms differ in flavour and use (coriander leaves vs seed), search and comparison treat them as different items | V1 |
| **Ingredient alias** | A name for an ingredient-and-form or a dish | Unique within a language and target. One alias may not point to two targets in the same language without a disambiguation note | Language, script, region of use | Dhania, cilantro, धनिया | “Coriander” alone is ambiguous in English (leaf or seed) | V1 |
| **Preparation state** | What the cook does to the ingredient in this recipe | Controlled list | Recipe ingredient lines | Finely sliced; soaked; fried golden | Some states become forms when sold that way (ginger paste) | V1 (light) |
| **Cooking technique** | A named method | Controlled list with aliases | Recipe steps; variant characteristics | Dum; tadka; steaming; deep-frying | Culture-specific names (dum) are techniques, not dishes | V1 (light) |
| **Equipment** | A tool needed or traditionally used | Controlled list | Recipe steps; alternatives | Handi; pressure cooker; steamer | Traditional tool vs a home substitute, both recorded | V1 (light) |

### Classification and context

| Entity | Definition | Identity rule | Main relationships | Example | Edge cases | Scope |
| --- | --- | --- | --- | --- | --- | --- |
| **Dietary classification** | A diet label calculated from a recipe’s ingredients | Calculated, never typed by hand: vegetarian, vegan, egg-free and similar | Recipe versions | Vegetarian (contains milk) | “Vegetarian” differs by culture (egg). Show what it contains, not just a label. Any unknown ingredient status makes the label unknown rather than assumed | V1 |
| **Allergen** | A recognised allergen carried by an ingredient | Controlled list based on major allergen lists | Ingredients; calculated per recipe | Tree nuts (cashew); milk; gluten | Each ingredient form has an allergen status of contains, does not contain, or unknown (corrected). Composite ingredients (biryani masala, ginger-garlic paste) inherit from their components, and a blend with unknown composition is unknown. Optional ingredients and alternatives are evaluated separately (“contains cashew if the optional garnish is used”). A recipe is never shown as free of an allergen while any line is unknown | V1 |
| **Meal and course** | When or how a dish is usually eaten | Controlled list | Dishes, variants | Main; dessert; breakfast; street food | Same dish, different course by region (ta’ameya is breakfast in Egypt) | V1 (light) |
| **Cultural occasion** | An event or festival with which a dish is associated | Name plus a source | Dishes, variants, communities | Eid; Durga Puja; Fiestas Patrias | Never implied for a whole religion or country without a source | Future (field reserved) |

### Provenance and quality

| Entity | Definition | Identity rule | Main relationships | Example | Edge cases | Scope |
| --- | --- | --- | --- | --- | --- | --- |
| **Source** | Anything consulted: book, website, dataset, person, archive | One per work, with URL or citation, author, date and type | Licences; claims and recipes it supports | UNESCO couscous file; a family cook interview | A person as a source needs consent | V1 |
| **Licence** | The terms under which material may be used | Controlled list with version: CC0 1.0, CC BY 4.0, CC BY-SA 4.0, proprietary, all rights reserved, own work | Sources; media; allowed uses | CC BY-SA 4.0 | The licence lives on each item, not just the source | V1 |
| **Attribution** | The credit text that must be shown | Generated from source and licence, then checked | Media; text; data | “Photo: A. Kumar, CC BY 4.0, via Wikimedia Commons” | Some licences require a “modified” note | V1 |
| **Verification record** | An audit entry for a status gate or a cultural review | Who, what, when, which version, outcome, notes | Recipe versions; claims | “Editorial reviewed by Amisha, self-review, 2027-02-03” | Records are never edited, only added | V1 |
| **Media asset** | A photo, video or illustration | Typed: original photo, documentary photo, stock photo or AI illustration. Licence and attribution required | Dishes, variants, recipe versions | Kitchen test photo of v3 | An AI illustration can never be attached as a recipe photo | V1 |
| **Claim** | A sourced statement about origin, history or typical characteristics | Statement, sources, confidence, status (established, widely held, contested, disputed) | Dishes, variants, areas, communities | Origin of jollof | Supports competing claims about the same thing | V1 |

**Future extensions** (room left in the model, not built): substitutions, nutrition, pantry search, user accounts and favourites, contributor submissions, translations of the interface, seasonality, price, utensil inventories and cultural occasions.

## Taxonomy hierarchy

The approved four levels stay: **dish family → dish → regional variant → recipe.** Two refinements make the structure honest about real cuisines:

- **The regional variant level is optional.** A recipe links to its variant when one exists, otherwise straight to the dish. Falafel needs this; a household dal often does too.
- **Families are many-to-many.** A dish may sit in more than one family (momo is both a dumpling and part of a Himalayan snack tradition), and a family is only an organising layer: it is never cooked, compared or given a recipe.

Below the recipe sits the **recipe version**, so verification statuses attach to an exact, unchangeable set of quantities and steps.

*Diagram: Every recipe belongs to a dish; a regional variant is optional (Culinary hierarchy · four approved levels plus recipe versions)*

Biryani example\
no named\
variant\
Dish family · groups distinct dishes; many-to-many\
Dish · one culinary identity, many names\
Regional variant (optional) · a place- or community-bound version\
Recipe · one cookable formulation and its choices\
Recipe version · immutable; statuses attach here\
Rice dishes: biryani, pulao, tehri · Biryani (aliases: biriyani, biriani) · Kolkata biryani; Hyderabadi biryani · Kolkata biryani, mutton, serves 6 · Version 3: Kitchen tested

The dashed path is the case where a dish has no documented regional variant. The model never creates an empty or invented variant to fill the level.

**Where the strict hierarchy is not enough**, typed relationships between dishes (next section) carry what a tree cannot:

- *Derived from:* tacos al pastor and shawarma.
- *Often confused with:* biryani and pulao.
- *Identity unresolved: jollof rice and ceebu jën, until verified*.

## Relationship model

*Diagram: Every link between dishes, places and claims carries its evidence (Relationship model · dish at the centre, every link with evidence)*

belongs to family\
typed links\
variant of\
recipe of\
associated with\
claims\
supported by\
Dish family · organising group\
Another dish · related, derived, confused\
Regional variant · optional level\
Dish · culinary identity\
Claim · origin and history\
Recipe · versions and statuses\
Place and people · area, cuisine, community\
Source · with licence and date

Every relationship below is a **typed, sourced assertion**, not a bare link. Each carries:

- **Sources:** at least one.
- **Status:** established, widely held, contested or disputed.
- **Confidence:** high, medium or low.
- **Note:** optional, explaining any disagreement.

A relationship with no source cannot be published. Competing claims sit side by side, and the page shows them as competing.

| Relationship | From → to | Meaning | Rule | Example |
| --- | --- | --- | --- | --- |
| `belongs_to_family` | Dish → family | Organising membership | Many-to-many. Never implies shared origin | Kheer → rice pudding family |
| `regional_variant_of` | Variant → dish | The variant is a recognised version of exactly this dish | One parent dish only. Needs a named area or community and two or more sources | Kolkata biryani → biryani |
| `related_to` | Dish ↔ dish | Culinary kinship without a claim of descent | Symmetric. The weakest link; prefer a more specific type when sources allow | Kheer ↔ arroz con leche |
| `derived_from` | Dish → dish | Sources state one developed from the other | Directional. Needs a status: widely held or contested | Tacos al pastor → shawarma |
| `influenced_by` | Dish or cuisine → dish or cuisine | Partial influence, not descent | Directional | Kolkata biryani → Awadhi cuisine |
| `often_confused_with` | Dish ↔ dish | Different dishes people mix up | Symmetric. Shown as a “not to be confused with” note | Biryani ↔ pulao; falafel ↔ ta’ameya is *not* this (ta’ameya is a variant) |
| `alternative_name_of` | Name → dish or variant | Same identity, another name | Implemented as an alias, never a separate dish | Biriyani → biryani (spelling variant). Only used where evidence shows the same identity |
| `associated_with_region` | Dish or variant → area | Where it is made or eaten, or claimed to originate | Typed role: origin claim, traditional area, popular in, diaspora | Hakata ramen → Fukuoka |
| `associated_with_cuisine` | Dish or variant → cuisine | Which tradition it belongs to | Many-to-many | Lucknowi biryani → Awadhi cuisine |
| `associated_with_community` | Dish or variant → community | A community’s own dish or version | Only with a source naming the community | Memoni biryani → Memon community |

**Added relationship (correction 2): `identity_unresolved`.** It links two names or records whose identity is not yet settled, such as kheer and payasam, kheer and payesh, jollof rice and ceebu jën, or maafe and domoda. Neither record is treated as an alias of the other, search shows both, and the link records what evidence would settle it. It is replaced by `alternative_name_of`, `regional_variant_of` or `related_to` only when sources and a cultural review support that.

**Origins are claims, not fields.** A dish has no single “country of origin” field. It has zero or more origin claims, each with sources, a status and a confidence.

- **Jollof rice:** a claim of Senegambian (Wolof) origin, marked as widely held, sits beside the current Ghana–Nigeria rivalry, which is a claim about popularity rather than origin.
- **Falafel:** a claim of Egyptian origin, marked as widely held, sits beside Levantine and Israeli national claims, marked as contested.

## Regional variants versus recipe variations

Not every difference is a regional variant. Dishverse separates eight kinds of difference, and only the first creates a regional variant.

### The test for a regional variant

A version becomes a **regional variant** only when all four hold:

1. **It has a name tied to a place or community** (Kolkata, Hakata, Memoni), used consistently in at least two independent sources.
2. **It has documented characteristic differences** in ingredients, technique or structure, not only a protein swap.
3. **People from that place or community recognise it** as their version. A cultural review, or a source from inside the community, is the best evidence.
4. **It is the same dish,** not a different dish that happens to share a name.

If a version fails any of these, it is modelled as one of the other seven kinds below.

### Biryani worked through

| Kind of difference | What it is | Biryani example | How Dishverse models it |
| --- | --- | --- | --- |
| **Regional variant** | Recognised place- or community-bound version | Hyderabadi (Deccan); Lucknowi or Awadhi; Kolkata, which sources describe as an Awadhi offshoot that developed after Nawab Wajid Ali Shah’s exile to Kolkata in 1856, with potato; Thalassery (Malabar is a broader regional label, not a synonym); Ambur (Arcot biryani is a broader historical label, not a synonym); Memoni (a community) | Variant record linked to area or community, with sourced characteristics |
| **Protein choice** | A different main protein, no new identity | Chicken, mutton, fish, egg biryani | A choice on the recipe. Wikidata lists chicken, mutton and egg biryani as subclasses; Dishverse does not copy that |
| **Vegetarian adaptation** | Meat removed or replaced | Vegetable biryani | Recipe with `adaptation = vegetarian`, linked to the variant it adapts. Labelled as an adaptation. Tehri, a separate vegetarian rice dish, is linked as `related_to`, not as an adaptation |
| **Vegan adaptation** | No animal products (ghee, yoghurt, milk replaced) | Dairy-free vegetable biryani | Recipe with `adaptation = vegan`. Its calculated diet label must agree |
| **Dietary adaptation** | Changed for health, allergy or religious rules | Low-oil; nut-free (no cashew) | `adaptation` field plus calculated allergens. Not shown as the traditional form |
| **Cooking-method variation** | A different technique within the same variant | Hyderabadi *kacchi* (raw marinated meat layered with rice) vs *pakki* (meat cooked first); pressure-cooker method | Technique attribute on the recipe. Kacchi vs pakki is traditional and documented; pressure cooker is an equipment adaptation |
| **Household variation** | One family’s way | “My grandmother’s Kolkata biryani” | A recipe with a household note and its source (with consent). Never promoted to a variant |
| **Modern fusion** | A new dish combining traditions | Biryani-stuffed pizza; “biryani” burritos | Out of V1. If added later, a separate dish with `influenced_by` links |

**When a protein does carry identity.** Coastal biryanis such as those of Mangalore and Bhatkal are often fish or seafood-based. The variant is defined by the place, and fish is recorded as a typical characteristic of that variant. It is not a separate “fish biryani” variant.

**Biryani versus pulao** (flagged overlap). They are two dishes, linked as `often_confused_with`.

- Biryani is usually described as rice and meat cooked separately, then layered.
- Pulao is usually described as cooked together in one pot.

This is a typical distinction, not a rule that every recipe obeys, so it is stored as sourced typical characteristics. It is not used as a hard classifier.

## Regional and cultural identity model

A dish is never assumed to belong to one modern country. Place and people are modelled separately, and both can be historical.

### Geographic areas

| Area type | Example | Notes |
| --- | --- | --- |
| Continent and macro-region | Africa; South Asia | Used only for coverage targets and browsing, never as a dish’s identity |
| Country | India; Pakistan; Ghana | Current sovereign states |
| State or province | Telangana; West Bengal; Hokkaido |  |
| City or locality | Hyderabad; Kolkata; Ambur; Hakata (Fukuoka) | Most regional variants are named here |
| Historical region | Awadh; the Mughal Deccan; British Raj | Has validity dates. Shown as “historical” |
| Cross-border cultural region | Bengal (India and Bangladesh); Punjab (India and Pakistan); Senegambia; the Levant; the Maghreb; the Himalaya | Can have several parent countries at once |

- Bengal is not contained in India or in Bangladesh: it overlaps both. The model keeps containment and overlap apart (see the table below).
- An area can stop existing and still be the right answer for history. Awadh is the historical home of Lucknowi biryani.

**Four kinds of geographic link (correction 4):**

| Link | Meaning | Example | Rule |
| --- | --- | --- | --- |
| `contained_in` | Wholly inside another area, for the stated period | Hyderabad ⊂ Telangana ⊂ India | Strict hierarchy; no loops |
| `overlaps` | Shares territory with another area without being inside it | Bengal overlaps India (West Bengal) and Bangladesh; Punjab overlaps India and Pakistan | Never used to infer containment |
| `historically_related_to` | A predecessor, successor or historical name, with dates | Awadh (historical) → part of present-day Uttar Pradesh; Hyderabad State → parts of Telangana, Karnataka and Maharashtra | Carries dates and a source; does not mean the areas are the same |
| Cultural association | A dish, cuisine or community linked to an area | Lucknowi biryani associated with Awadh and Lucknow | A dish-to-area role (origin claim, traditional area, popular in, diaspora), not a geographic fact |

### Cuisines and communities

- **A cuisine** is a tradition with a scope note: Awadhi, Hyderabadi, Bengali, Peranakan (Nyonya), Newar, Tex-Mex. Cuisines link to areas and to communities, never only to a country.
- **A cultural community** is recorded only when a source ties it to the dish: Memon (Memoni biryani), Newar (early spread of momo in the Kathmandu Valley), Lebanese Mexicans (tacos árabes and al pastor), Wolof (the name jollof).
- **Diaspora** is a role, not a separate entity: “Sindhi kadhi, as cooked by the Sindhi diaspora in India” links the variant to the Sindhi community and to India with the role `diaspora`.

### How a dish attaches to places

Every association has a role, so the map can show the right thing:

| Role | Meaning | Map display |
| --- | --- | --- |
| `origin_claim` | Sources say it began here | A marker, styled as “claimed origin”, with the claim’s status |
| `traditional_area` | Where the variant is traditionally made | The variant’s main marker |
| `popular_in` | Widely eaten here, without a claim of origin | A lighter marker |
| `diaspora` | Carried and kept by a diaspora community | A marker with the community name |

### Contested and shared origins

- Several `origin_claim` associations can exist for one dish, each with sources and a status. None is shown as the winner unless sources overwhelmingly agree.
- **Jollof rice** has an origin claim for the Senegambia region (Wolof), marked widely held, and traditional areas in Ghana, Nigeria, Senegal, The Gambia, Sierra Leone and Liberia. The Ghana and Nigeria rivalry is about which version is best, so it is not recorded as an origin claim.
- **Couscous** is attached to Algeria, Mauritania, Morocco and Tunisia jointly, following UNESCO’s 2020 joint inscription, with the Maghreb as the shared cultural region.
- **Momo** has origin claims for Tibet and for the Newar community of the Kathmandu Valley, both marked contested.
- Pages use neutral wording, such as “associated with” or “claimed to originate in”, and never “invented by” without strong evidence.

## Ingredient taxonomy

### The layers

| Layer | Question it answers | Example |
| --- | --- | --- |
| **Canonical ingredient** | What food is this? | Coriander (*Coriandrum sativum*) |
| **Ingredient form** | Which physical form, behaving differently in cooking or shopping? | Coriander leaves; coriander seed; ground coriander |
| **Alias** | What do people call this ingredient-and-form? | Coriander leaves = cilantro (US) = dhania patta (Hindi) |
| **Preparation state** | What does this recipe do to it? | Finely chopped |
| **Quantity and unit** | How much, in which unit, exact or a range or qualitative? | 1 cup loosely packed; 2 to 3 g; a handful |
| **Ingredient group** | Which part of the recipe is it for? | For the marinade; for the rice layer |

A recipe line links to an **ingredient form**, never to a bare name. Aliases are only for finding the right form.

### Synonyms versus genuinely different ingredients

| Example | Same or different? | How it is modelled |
| --- | --- | --- |
| Coriander leaves, cilantro, dhania (patta) | **Same** ingredient-and-form | One form, three aliases, each with language and region |
| Coriander leaves vs coriander seed | **Different forms** of one plant | Two forms of the ingredient coriander. Never interchangeable in search or comparison |
| “Coriander” alone | **Ambiguous** | Not allowed as a recipe line. Editors must pick leaves, seed or ground |
| Fresh turmeric vs turmeric powder | **Different forms** | Two forms. Conversion between them is an editorial substitution note, not a unit conversion |
| Whole cumin vs ground cumin | **Different forms** | Two forms, each with its own density |
| Onion vs finely sliced onion | **Same form, different preparation** | Form = whole onion, preparation = finely sliced. Search treats them as one ingredient |
| Fresh ginger vs ginger paste | **Different forms** | Ginger paste is a form because it is bought and stored that way. A ginger-garlic paste is a composite ingredient, made of ginger and garlic |
| Basmati, gobindobhog, seeraga samba, jasmine, Japanese short-grain rice | **Different ingredients** under the parent “rice” | Child ingredients of rice. Each is distinct because variants depend on it: Ambur biryani is described with seeraga samba, Bengali payesh with gobindobhog |
| Garam masala; biryani masala; ras el hanout | **Composite ingredients (spice blends)** | An ingredient marked as a blend, with an optional typical composition. Regional versions differ (a Bengali garam masala differs from a Punjabi one), so the blend can carry regional notes |
| Ghee vs clarified butter vs butter | Ghee and clarified butter are **close but not identical**; butter is **different** | Separate forms of the butter family, with a substitution note. Not merged |

### How the taxonomy supports the V1 features

- **Search:** typing “dhania”, “cilantro” or "धनिया" finds the same form. Searching “coriander” offers leaves or seed. The parent ingredient “rice” finds every rice variety.
- **Recipe scaling:** quantities are stored in standard units, so scaling multiplies them. Qualitative amounts (“a handful”, “to taste”) do not scale and say so. Counts of whole items (3 onions) scale with rounding.
- **Unit conversion (R12):** form-level densities convert volume to weight (1 cup of basmati rice to grams). Forms without a density show only the original unit.
- **Ingredient comparison:** the comparison matches on canonical ingredient and form. Kolkata and Hyderabadi biryani both use basmati rice (match), while potato appears only in Kolkata (unique). Different preparation states still count as the same ingredient.

**V1 boundary:** no NLP parser and no nutrition engine. Editors pick ingredient forms from the controlled list, and adding a new ingredient or alias goes through review.

## Comparison semantics

V1 compares the **regional variants of one dish**. Related dishes, like kheer and arroz con leche, are linked but never put into the comparison view as if they were variants.

The comparison keeps two kinds of information apart and labels them on screen:

- **Typical (sourced):** what a variant usually is, taken from cited sources and shown with citations. For example, “Kolkata biryani typically includes potato and egg.”
- **This recipe (calculated):** facts computed from one Dishverse recipe version. For example, “This recipe uses 400 g potato; total time 2 h 10 min.”

| Attribute | Variant level (typical, sourced) | Recipe level (calculated) | Notes |
| --- | --- | --- | --- |
| **Shared ingredients** | Ingredients typical of every compared variant | Ingredients present in every compared recipe | Matched by canonical ingredient and form |
| **Unique ingredients** | Typical of one variant only | Present in one recipe only |  |
| **Characteristic ingredients** | The few that define the variant, from sources (potato in Kolkata biryani) | Not calculated: characteristic is a sourced judgement | Shown highlighted |
| **Optional ingredients** | “Sometimes includes”, from sources | Lines flagged optional in the recipe | Optional lines are excluded from “shared” |
| **Ingredient quantities** | Not shown: typical quantities vary too widely | Grams or units per serving, normalised to the same number of servings | Only between recipes, never stated as “the” amount for a variant |
| **Cooking techniques** | Typical technique (dum; kacchi or pakki) | Techniques used in the recipe steps |  |
| **Flavour profile** | Sourced descriptors from a controlled list (smoky, tangy, sweet, aromatic) | Not calculated in V1 | No invented scores or radar charts |
| **Texture** | Sourced descriptors (separate grains, soft, crisp crust) | Not calculated |  |
| **Cooking time** | Not shown as typical | Active and total time from the recipe | Kitchen-tested times are marked as measured |
| **Difficulty** | Not shown as typical | Editor’s rating on the recipe, with the reason (“layering and sealing for dum”) | A recipe attribute only |
| **Cultural context** | Region, community, occasions, history, competing origin claims | Not applicable | Always sourced |

**Three ingredient comparison states (correction 5):**

| State | When | Example |
| --- | --- | --- |
| Exact match | Same canonical ingredient and same form | Basmati rice in both recipes |
| Related | Same ingredient in a different form, or a sibling under the same parent | Whole cumin vs ground cumin; basmati vs seeraga samba (both rice); ghee vs butter |
| Different | No shared ingredient identity | Potato vs no potato |

Shared, unique and characteristic ingredients are computed with these states, and “related” is shown as its own colour, never counted as a match.

**Rules:**

- A comparison needs at least two variants of the same dish. A dish without variants shows no comparison.
- When recipe-level facts are compared, each recipe’s verification status is shown beside it, so an untested recipe is never presented as equal to a tested one.
- Missing data is shown as missing, never filled with a guess.
- Ramen needs separate classification axes for broth (for example tonkotsu), seasoning tare (shio, shoyu, miso) and noodle characteristics, each independent of regional identity. They are typical-characteristic attributes, not variant levels.

**Out of scope for V1:** comparing different dishes (kheer against arroz con leche), comparing families, and nutrition comparisons.

## Twelve-dish stress test

Each example was checked against the model.

- **Sources:** UNESCO files are primary. Most other sources are reputable secondary sources: Michelin Guide, National Geographic, NPR, the Smithsonian, History Today, national tourism boards and Wikipedia, used as a lead.
- **Variant lists are provisional.** They are candidates for Phase 2.5-style research, not approved content.
- **No variant was added** that the sources did not name.

| Example | Family | Dish(es) | Candidate regional variants | Recipe choices, not variants | Ambiguities found | Key relationships | Verdict for the model |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Biryani** | Rice dishes (neutral grouping) | Biryani | Hyderabadi, Lucknowi (Awadhi), Kolkata, Thalassery, Ambur, Memoni, Sindhi, Dhakai | Chicken, mutton, fish, egg; vegetarian adaptation | Kacchi vs pakki is a method within Hyderabadi. Wikidata mixes protein versions into variants | Often confused with pulao; Kolkata influenced by Awadhi | **Fits** |
| **Pizza** | Topped flatbreads | Pizza | Neapolitan (the craft is UNESCO-listed, 2017); Roman; Sicilian; New York-style; Chicago deep-dish (to be researched) | Margherita, marinara and other named toppings are recipes; wood oven vs home oven is a method | Is Chicago deep-dish still pizza or a separate dish? Kept as a variant pending sources | Related to lahmacun and manakish (other topped flatbreads) | **Fits**, with the deep-dish question open |
| **Ramen** | Noodle soup | Ramen | Sapporo (miso), Hakata (tonkotsu), Kurume, Kitakata (shoyu), Tokyo (shoyu), Yokohama iekei | Toppings; noodle thickness | **Several separate axes cut across region (corrected): broth (tonkotsu pork-bone, chicken, seafood), seasoning tare (shio, shoyu, miso) and noodle characteristics (thickness, curl). Tonkotsu is a broth, not a tare**. Tsukemen is a separate dish. Wikidata’s “People’s Republic of China” origin is anachronistic | Derived from Chinese wheat-noodle soups (contested detail); related to pho | **Fits** with broth, seasoning and noodle axes kept separate from regional identity |
| **Empanadas** | Filled pastries and turnovers | Empanada | Argentine regional styles (Tucumán, Salta, Córdoba, Mendoza), Chilean de pino, Colombian corn empanada, Galician empanada gallega | Filling; baked vs fried | **Same name, different dish:** Bolivian salteña vs the Argentine empanada salteña. Variants nest (Argentina, then province). The empanada gallega is a large pie | Related to samosa and pastel | **Fits** with nested areas and a name-collision rule |
| **Rice pudding** | Rice pudding | Kheer; arroz con leche; sütlaç; firni | Kheer: North Indian rice kheer; Bengali payesh (gobindobhog rice, nolen gur); Kerala paal payasam | Sugar vs jaggery; nuts; saffron | **Identity unresolved (corrected): payasam and payesh may be regional names for kheer, distinct dishes, or both depending on the preparation. They stay separate candidate records until cultural research decide**s. Pradhaman and firni are separate dishes | Kheer related to arroz con leche (not variants) | **Fits** with unresolved-identity links |
| **Jollof rice** | One-pot rice dishes | Jollof rice | Ghanaian, Nigerian (including the smoky party style), Senegalese/Gambian (benachin), Sierra Leonean, Liberian | Protein; rice type | Thieboudienne is widely described as the earlier Senegalese dish, so it is a separate dish with an origin link. The name derives from “Wolof” | Names to verify: benachin, riz au gras. Ceebu jën stays a separate identity pending verification | **Fits** with origin claims |
| **Curry** | **None** | None as a single dish | n/a | n/a | “Curry” is an English umbrella word applied by colonial-era Europeans to many unrelated sauced dishes, most often traced to the Tamil *kari*. It is not one dish or one family | Specific dishes such as Japanese kare raisu or a Kerala fish curry are separate dishes | **D**ecide per context, on evidence (corrected). The broad English word is not modelled as one dish; specific dishes that carry the name, such as Japanese karē raisu, are assessed as dishes in their own right |
| **Dumplings** | Dumplings (many-to-many) | Momo; jiaozi; gyoza; manti; mandu; pierogi | Momo: Tibetan, Nepali (Newar *mamacha*), Darjeeling/Sikkim. Manti: Turkish (Kayseri), Uzbek, Afghan mantu, Armenian (to research) | Filling (yak, buff, chicken, vegetable); steamed vs fried (kothey) | Jhol momo and C-momo are serving styles, not regions. Momo’s origin (Tibet or Newar traders) is contested | Gyoza derived from jiaozi (widely held) | **Fits.** Serving styles are a method attribute |
| **Flatbread** | Flatbread (very broad) | Naan, roti, paratha, injera, tortilla, pita | Paratha: unclear | Lachha (layering technique); aloo (filling) | Malabar parotta: variant of paratha or a separate dish? Many “variants” are really technique or filling. Too broad for V1 | Many related\_to links | **Fits the model**, but no flatbread dish is ready for V1 |
| **Kebab** | Kebab (umbrella) | Shish kebab, seekh kebab, döner, shawarma, gyros, tacos al pastor | Within each dish, regional styles exist but were not researched | Meat; skewer vs vertical spit | “Kebab” means different things in Turkish, Persian and South Asian use. Shawarma is the Levantine version of the Ottoman vertical-spit döner. Tacos al pastor developed from shawarma brought by Lebanese immigrants to Puebla | Derived from: al pastor → shawarma → döner (sources broadly agree, details contested) | **Fits.** Deferred from V1: too much family-level ambiguity for a first release |
| **Noodle soup** | Noodle soup | Ramen, pho, laksa, thukpa, mohinga, khao soi | Pho: Hanoi (northern) and Saigon (southern), with Nam Định as the claimed birthplace. Laksa: Penang asam, Katong (Singapore), Sarawak, Johor, Kedah | Pho bò (beef) vs phở gà (chicken) is protein; laksa toppings | Laksa splits first by broth type (asam vs curry), then by place. “Curry laksa” and “curry mee” overlap as names | Pho and ramen related through noodle-soup family only | **Fits.** Laksa needs the broth-type attribute, like ramen’s tare |
| **Dal** | Dal dishes | Depends: dal is also an ingredient (split pulses) | Not clear: “Gujarati dal” and “Bengali dal” may be regional ways of making everyday dal, or separate dishes | Pulse type (toor, masoor, moong) | **Word used at three levels:** ingredient, generic dish and family. Named dishes (dal makhani, sambar) are separate dishes | Sambar related to dal | **Fits** only with a decision. Deferred: needs cultural review before choosing a model |

**What the stress test changed in the model:**

1. A **typical-characteristic attribute axis** (ramen broth, seasoning and noodles; laksa broth type) that is not a variant level.
2. A **name-collision rule:** two dishes can share a name (salteña), and aliases are unique per language and target.
3. **An identity\_unresolved link for names such as payasam, payesh, ceebu jën, maafe and domoda, instead of assuming they are aliase**s.
4. **Evidence-based identity decisions for broad words (curry, kebab): a word can be an umbrella term in one context and the name of a specific dish in another (Japanese karē raisu), so each use is decided on its evidence**.
5. **Nested areas** for variants inside variants (Argentina, then Tucumán).

## Launch collection

### Flagged overlaps, resolved

| Overlap | Resolution |
| --- | --- |
| Ramen vs noodle soup | Noodle soup is a **family**, not a dish. Ramen, pho and laksa are separate dishes in it, each with its own variants |
| Kebab vs shawarma | Kebab is an **umbrella family**. Shawarma is a dish derived from döner. The whole family is **deferred** until reviewers and sources are in place |
| Kheer vs rice pudding | Rice pudding is a **family**. Kheer and arroz con leche are separate dishes, linked by `related_to`, and both are in V1 |
| Lasagna | **Removed.** Its variation is mostly by filling, and Europe is already well covered |
| Bread pudding | **Removed** for the same reasons |
| Biryani vs pulao | **Two dishes**, linked `often_confused_with`. Both are in V1 |

### How candidates were scored

The nine criteria from the brief are scored H (high), M (medium), L (low), or ? (unknown):

| Code | Criterion |
| --- | --- |
| Sig | Cultural significance |
| Var | Strength of regional variation |
| Src | Credible sources |
| Lic | Licensing feasibility: whether the method in this report can be applied |
| Ing | Ingredients available in India for kitchen testing |
| Pho | Photography feasibility |
| Eff | Editorial effort, where H means low effort |
| Rev | A cultural reviewer is likely to be found |
| Cmp | Value to the comparison feature |

**Reviewer availability is “?” for most non-Indian dishes.** That is honest, not a fault: finding reviewers is a task before each dish is researched.

### Coverage approach

The old split of 15 Indian and 15 international dishes is replaced by catalogue-wide targets (Phase 2.3, amendment 2). South Asia stays the largest single region, because it serves the India-first audience and has the most accessible reviewers and ingredients, but it is capped at 40%.

| Macro-region | Dishes in the 30 | Share | Target |
| --- | --- | --- | --- |
| South Asia (including the Himalaya) | 11 | 37% | at most 40% |
| Latin America | 4 | 13% | at least 2 dishes |
| Africa | 4 | 13% | at least 10% |
| Southeast Asia | 3 | 10% | at least 2 dishes |
| Middle East and Central Asia | 3 | 10% | at least 2 dishes |
| Europe and North America | 3 | 10% | at most 20% combined |
| East Asia | 2 | 7% | at least 2 dishes |
| Oceania | 0 | 0% | first expansion, with community partners |

### Recommended initial 10-dish release

The release spans 7 macro-regions and keeps every V1 feature working: dish pages, comparison, map, search and cooking mode. Dishes were chosen for strong documented variants, ingredients that can be tested in India, and one clear model lesson each.

| # | Dish | Region | Candidate regional variants (subject to research) | Est. recipes | Scores | Why it is in the first release |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Biryani | South Asia | Hyderabadi, Lucknowi, Kolkata, Thalassery, Ambur, Memoni | 5–6 | Sig H · Var H · Src H · Lic H · Ing H · Pho H · Eff M · Rev H · Cmp H | Vertical slice; protein vs variant rule |
| 2 | Kheer | South Asia | North Indian rice kheer, Bengali nolen gurer payesh, Kerala paal payasam | 2–3 | H · M · M · H · H · H · H · H · M | Kheer, payasam and payesh identity questions |
| 3 | Momo | South Asia (Himalaya) | Tibetan, Nepali (Newar), Darjeeling/Sikkim | 2–3 | H · M · M · H · H · H · H · M · M | Contested origin; serving style vs region |
| 4 | Ramen | East Asia | Sapporo miso, Hakata tonkotsu, Kitakata shoyu, Tokyo shoyu | 3–4 | H · H · H · H · M · H · M · ? · H | Broth, seasoning and noodle axes; MAFF as a source |
| 5 | Pho | Southeast Asia | Hanoi (northern), Saigon (southern) | 2 | H · M · H · H · M · H · M · ? · M | Clean two-variant comparison |
| 6 | Pizza | Europe and North America | Neapolitan, Roman, Sicilian, New York-style, Chicago deep-dish | 3–5 | H · H · H · H · H · H · H · ? · H | Diaspora variants; named toppings as recipes |
| 7 | Falafel | Middle East | Egyptian ta’ameya (fava), Levantine (chickpea) | 2 | H · M · H · H · H · H · H · ? · H | Contested origin; one characteristic ingredient defines the split |
| 8 | Jollof rice | Africa | Ghanaian, Nigerian, Senegalese/Gambian (benachin), Sierra Leonean | 3–4 | H · H · H · H · H · H · M · ? · H | Competing claims without picking a winner |
| 9 | Empanadas | Latin America | Argentine (Tucumán, Salta), Chilean de pino, Colombian corn | 3–4 | H · H · H · H · H · H · M · ? · H | Nested areas; name collision with Bolivian salteña |
| 10 | Arroz con leche | Latin America and Spain | Spanish (Asturian), Mexican, Peruvian | 2–3 | H · M · M · H · H · H · H · ? · M | Related to kheer without being its variant |
|  | **Total** | 7 macro-regions |  | **27–36** |  |  |

### Recommended complete 30-dish V1 collection

The initial 10, plus these 20:

| # | Dish | Region | Candidate regional variants (subject to research) | Est. recipes | Scores | Note |
| --- | --- | --- | --- | --- | --- | --- |
| 11 | Dosa | South Asia | Udupi masala, Mysore masala, Davangere benne | 2–3 | H · M · M · H · H · H · H · H · M | Fermented batter technique |
| 12 | Sambar | South Asia | Tamil, Karnataka (Udupi), Kerala | 2–3 | H · M · M · H · H · H · H · H · M | Related to dal |
| 13 | Khichdi | South Asia | Gujarati, Bengali khichuri, Bihari | 2–3 | H · M · M · H · H · M · H · H · M | Ven pongal handled as `related_to` pending review |
| 14 | Kadhi | South Asia | Punjabi (with pakora), Gujarati (sweeter), Rajasthani, Sindhi (tamarind base) | 3–4 | M · H · M · H · H · M · H · H · H | Sindhi kadhi lacks the yoghurt base, an edge case for “same dish” |
| 15 | Pulao | South Asia | Kashmiri, Awadhi yakhni, Bengali basanti | 2–3 | H · M · M · H · H · H · H · H · M | Pairs with biryani |
| 16 | Chole | South Asia | Pindi, Amritsari | 1–2 | H · L · M · H · H · H · H · H · L | Weakest variation; may publish without variants |
| 17 | Samosa | South Asia | Punjabi, Bengali shingara | 2 | H · M · M · H · H · H · H · H · M | Related to sambusa and samsa |
| 18 | Haleem | South Asia and Middle East | Hyderabadi, Pakistani, Iranian halim | 2–3 | H · M · M · H · H · M · M · M · M | Replaces paratha; related to harees |
| 19 | Bibimbap | East Asia | Jeonju, Jinju, Tongyeong | 2–3 | H · M · M · M · M · H · M · ? · M | Korean portals as a source (conditional licence) |
| 20 | Laksa | Southeast Asia | Penang asam, Katong, Sarawak, Johor | 3–4 | H · H · M · H · L · H · M · ? · H | Broth-type axis; some ingredients hard to find |
| 21 | Adobo | Southeast Asia | Tagalog classic, adobong puti, Bicolano adobo sa gata | 2–3 | H · M · L · H · H · M · M · ? · M | Sources to be found |
| 22 | Kibbeh | Middle East | Lebanese baked (bil sanieh), Syrian, Iraqi (Mosul) kubba | 2–3 | H · M · L · H · M · H · L · ? · M | Sources to be found |
| 23 | Manti | Middle East and Central Asia | Turkish (Kayseri), Uzbek, Afghan mantu, Armenian | 3–4 | H · H · L · H · H · H · L · ? · H | Cross-border dumpling |
| 24 | Couscous | Africa | Moroccan, Algerian, Tunisian | 3 | H · H · H · H · M · H · M · ? · H | UNESCO joint inscription (2020) |
| 25 | Egusi soup | Africa | Yoruba and Igbo styles | 1–2 | H · M · L · H · L · M · L · ? · M | Community-based variants; reviewers essential |
| 26 | Maafe (groundnut stew) | Africa | Senegalese/Malian maafe, Gambian domoda, Ghanaian groundnut soup | 2–3 | H · M · L · H · H · M · L · ? · M | Identity unresolved: maafe, domoda and groundnut soup kept separate until evidence decides |
| 27 | Tamales | Latin America | Mexican (corn husk), Oaxacan (banana leaf), Guatemalan, Salvadoran | 3 | H · H · M · H · L · H · M · ? · H | Masa availability in India is limited |
| 28 | Ceviche | Latin America | Peruvian (UNESCO-listed practice, 2023), Ecuadorian, Mexican | 2–3 | H · H · H · H · M · H · H · ? · H | Raw-fish food-safety note needed |
| 29 | Goulash | Europe | Hungarian gulyás, Czech guláš, Austrian Gulasch | 2–3 | H · M · M · H · H · H · H · ? · M | Cross-border; pörkölt is a separate dish |
| 30 | Cheesecake | Europe and North America | New York, Basque burnt (San Sebastián), Japanese soufflé, German Käsekuchen | 3–4 | M · H · M · H · M · H · H · ? · H | Strong comparison value |
|  | **Remaining 20** |  |  | **44–61** |  |  |

**Estimated recipe count for the full collection: 71 to 97 recipes**, in line with the 60 to 100 target:

- Initial 10: 27 to 36 recipes.
- Remaining 20: 44 to 61 recipes.

The final count depends on how many variants survive research. Dishes with fewer documented variants (chole, egusi soup) may launch with one or two recipes rather than invented variants.

### Deferred dishes

| Dish | Why deferred |
| --- | --- |
| Curry | The broad English word is an umbrella term. Specific dishes named curry may be assessed later on their own evidence |
| Dal (generic) | The word works at three levels (ingredient, dish, family). Named dal dishes will be considered after a cultural review decides the model |
| Paratha | Too many technique and filling forms; Malabar parotta’s status is unclear. Replaced by haleem |
| Kebab, shawarma, döner | Family-level ambiguity and contested origins; needs reviewers. Relationships are already modelled |
| Lasagna, bread pudding, pancakes | Variation is mostly by filling or style, and Europe is near its cap |
| Tacos | Varies by filling more than region; al pastor is better handled with the kebab family |
| Fried rice | Most “variants” are separately named dishes (nasi goreng, khao pad) |
| Paella | Regional variation outside Valencia not yet evidenced |
| Rajma, kachori, halwa, ladoo | Weak regional variation, or a family of distinct sweets. Halwa also overlaps with Middle Eastern halva |
| Jiaozi, gyoza | The dumpling family is already represented by momo and manti |
| Oceania (e.g. pavlova, Pacific earth-oven cooking) | Pavlova has a contested Australia–New Zealand origin but no documented regional variants. Pacific Islander food knowledge needs community partnership and consent. Planned for the first expansion |

## Estimated content production effort

This uses the unit assumptions approved in the amended Phase 2.3 report:

- Dish page: 4 h.
- Variant page: 1.5 h.
- Recipe to Editorial reviewed: 5 h.
- Arranging a cultural review: 0.5 h per recipe.
- Kitchen test: 2.5 h, plus ₹750 of ingredients (₹900 for biryani).
- Photography: 0.5 h per tested recipe, plus 0.5 h per dish page.

For each recipe, the variant page, recipe and review together come to 7 h. Each published regional variant is assumed to have one recipe. Kitchen testing covers one recipe per dish, plus a second biryani recipe. Engineering (about 385 h) and infrastructure are separate and unchanged.

|  | Initial 10-dish release | Complete 30-dish collection |
| --- | --- | --- |
| Recipes assumed | 31 (range 27 to 36) | 84 (range 71 to 97) |
| Editorial | 10×4 + 31×7 = **257 h** | 30×4 + 84×7 = **708 h** |
| Kitchen testing | 11×2.5 = **27.5 h** | 31×2.5 = **77.5 h** |
| Photography | 11×0.5 + 10×0.5 = **10.5 h** | 31×0.5 + 30×0.5 = **30.5 h** |
| **Content total** | **about 295 h** (range 267 to 330) | **about 816 h** (range 725 to 907) |
| Ingredient cash | 2×₹900 + 9×₹750 = **₹8,550** | 2×₹900 + 29×₹750 = **₹23,550** |
| Calendar at 15 h a week | about 20 weeks | about 54 weeks |
| Calendar at 20 h a week | about 15 weeks | about 41 weeks |
| Maintenance after launch | 31×0.25 + 12×2 = about 32 h a year | 84×0.25 + 12×2 = about 45 h a year |

The 30-dish figure (about 816 h) is well above the earlier “480 hours” first-pass estimate, which assumed only about 45 recipes. The amended 60 to 100 recipe target explains the difference.

**Implications:**

- The 10-dish release is the realistic first public milestone, and it exercises every V1 feature.
- The remaining 20 dishes will take most of a year at part-time pace unless reviewers or contributors help.
- The biryani slice (about 52 h, part of the initial 10) will replace these assumptions with measured hours.

## Conceptual validation rules

Corrected under correction 8: every rule now says what happens when an **incomplete draft is saved** and when a record is **published**. Drafts may be incomplete, so work in progress is never lost. Publishing, and every status above Draft, requires the rule to pass. Phase 2.6 turns these into constraints and checks.

The columns use three outcomes:

- **Allowed:** the record saves with no prompt.
- **Warn:** the record saves with a visible warning and appears in the editor’s to-do list.
- **Block:** the action is refused.

| # | Prevents | Rule | Saving a draft | Publishing or raising status |
| --- | --- | --- | --- | --- |
| 1 | **Duplicate dish identities** | A new dish is compared with existing dishes on native name, transliterations, aliases and Wikidata ID. A match needs an editor decision: same identity, different identity, or identity\_unresolved | Warn | Block until decided |
| 2 |  | Two dishes may share a display name only with a disambiguation qualifier (“Salteña (Bolivia)” vs “Empanada salteña (Argentina)”) | Warn | Block |
| 3 | **Conflicting aliases** | An alias is unique per language and target. An alias is only added where evidence shows the same identity; otherwise the names are separate records linked by identity\_unresolved | Warn | Block |
| 4 |  | An ambiguous name (“coriander”) cannot stand as a recipe line; the editor must choose a form | Allowed in a draft | Block |
| 5 | **Regional variants without evidence** | A variant needs a named area or community, a documented characteristic difference and the source rule in row 13 | Allowed as a candidate variant | Block |
| 6 |  | A variant belongs to exactly one dish | Block | Block |
| 7 | **Protein choices as variants** | A variant whose only difference is its main protein, or named protein + dish, is rejected unless a source documents a distinct identity | Warn | Block unless reviewed |
| 8 |  | Diet and method changes are recorded as adaptations or technique attributes, not variants | Warn | Block |
| 9 | **Invalid ingredient relationships** | A recipe line must point to an ingredient form | Allowed as free text in a draft | Block |
| 10 |  | A form belongs to exactly one ingredient; parent and composition links cannot loop, and a composite cannot contain itself | Block | Block |
| 11 |  | Unit conversion only within a form that has a density; a change of form is a substitution note | Block automatic conversion | Block |
| 12 | **Unknown allergen status shown as safe** | A recipe is shown as free of an allergen only if every line, including optional ones, is known not to contain it | n/a | Automatic: unknown stays unknown |
| 13 | **Thin sourcing (correction 9)** | Three independent credible sources are preferred and two is the minimum, with at least one from inside the cuisine where available. Community-based evidence (a recorded interview with consent, a community publication) counts as a source. Any exception (only two sources, or none from inside the cuisine) needs a written reason. Sources that repeat one original are counted once | Allowed | Block for Source verified, publishing a variant, or an origin claim |
| 14 | **Unsupported origin claims** | An origin or history claim needs a source and a status. “Established” needs three independent sources and no credible dissent found | Allowed | Block |
| 15 |  | Origin wording is generated from the status (“claimed to originate”, “contested”); “invented by” only for established claims | n/a | Automatic |
| 16 |  | Containment, overlap, historical relationships and cultural associations stay distinct; a historical area is never shown as a modern one | Block | Block |
| 17 | **Restricted data in production** | Each item has source, licence and version, attribution and allowed uses. Non-commercial, research-only, unverified, Restricted or Unsuitable items never enter the publishing path | Allowed in research notes only | Block |
| 18 |  | Media need licence, author and image type. An AI illustration cannot attach to a recipe version | Block | Block |
| 19 | **Untested recipes labelled Kitchen tested** | Kitchen tested needs a kitchen-test record on that exact recipe version, with cook, date and notes | n/a | Block |
| 20 | **Changing a recipe after review** | Recipe versions are immutable. Any change to ingredients, quantities, servings, temperatures, times or instructions creates a new version, starting at Draft and verified afresh, with no status inherited from the version it replaces. Non-material metadata corrections are audited | Automatic | Automatic |
| 21 |  | Status is calculated from verification records and is never set by hand | Automatic | Automatic |
| 22 | **False claims of review** | Cultural review is a separate record. Self-reviews are labelled, and nothing is described as independently verified without a record from someone other than the author | Allowed (pending) | Block wording that claims a review that did not happen |

## Edge cases and unresolved decisions

### Edge cases the model already handles

| Case | Handling |
| --- | --- |
| A dish with no documented regional variants (chole, perhaps egusi soup) | Recipes attach directly to the dish; no comparison shown |
| A variant whose name repeats another dish (empanada salteña vs Bolivian salteña) | Separate records with disambiguation qualifiers |
| A regional variant that drops the dish’s usual base (Sindhi kadhi uses tamarind, not yoghurt) | Allowed if sources call it kadhi; the difference is recorded as a characteristic, and the cultural reviewer confirms |
| A dish with a precursor dish (thieboudienne before jollof) | Two dishes linked by an origin claim with `derived_from`, status widely held |
| A dish spanning a historical and a modern place (Lucknowi biryani: Awadh, Uttar Pradesh) | Area with validity dates plus the modern area |
| Names whose identity is unresolved (payasam, payesh, ceebu jën, maafe, domoda) | Separate candidate records linked by identity\_unresolved until evidence decides |
| Several classification axes (ramen broth, seasoning, noodles and region; laksa broth and region) | Independent typical-characteristic attributes alongside the variant |
| A dish in two families (momo) | Many-to-many family membership |
| Diaspora versions (Sindhi kadhi in India; New York pizza) | Area association with role `diaspora` or a variant tied to the diaspora area |
| Umbrella words (curry, kebab) | Decided per context on evidence: an umbrella or family in one use, a specific dish in another |

### Decisions recorded on 22 December 2026

1. **Pilaf family:** decided. Use a neutral rice-dish grouping (“Rice dishes”) without asserting that biryani descends from pilaf.
2. **Kheer and payasam:** decided. Their identity relationship stays pending (identity\_unresolved) until cultural research.
3. **Chicago deep-dish:** decided. Provisionally a pizza variant, pending sources.
4. **Maafe, domoda and related groundnut dishes:** remain unresolved.
5. **Ceebu jën and jollof rice:** separate identities pending verification.
6. **Generic dal:** deferred.
7. **Initial release:** approved to publish the 10-dish release once all publication gates pass.
8. **Cultural reviewers:** record availability honestly; pending where unknown.

### Carried forward (unchanged)

The licensing questions for INDB, MAFF, the Korean portals and IFCT stay open, as in the Phase 2.3 report. INDB does not block biryani research.

The mandatory pre-launch checks also stay: an IP India trademark search, and a recheck of DASHVERSE.

## Go/no-go recommendation for Phase 2.5

**Go, with conditions.** The conceptual model holds up against all twelve stress-test dishes. It needed five refinements, all made in this report, and no change to the approved four-level hierarchy or the V1 scope. Biryani is the best-evidenced and lowest-risk dish to research first.

Conditions for Phase 2.5 (biryani research):

1. Approve the conceptual model: entities, relationship types, the regional-variant test and the validation rules.
2. Approve the 10-dish initial release and the 30-dish collection, or amend them. Their variant lists stay provisional until researched.
3. Use a neutral rice-dish grouping for biryani and pulao (decided 22 December 2026).
4. Identify at least one cultural reviewer for biryani. If none is found, record “not reviewed” honestly; it does not block research.
5. Continue the INDB licence enquiry without blocking biryani research.

Nothing in this phase created application code, migrations, SQL tables or purchases. Phase 2.5 will not start without your approval.

## Research sources

Retrieved 18 December 2026 through web search, unless noted. UNESCO and government pages are primary sources. Other sources are secondary and are used only to identify candidate variants and claims for Phase 2.5-style research. Wikipedia is used as a lead, never as the final source for a published claim.

| Topic | Source | URL | Type | What it supports |
| --- | --- | --- | --- | --- |
| Biryani variants | Deccan Herald, “Journey of biryani” | https://www.deccanherald.com/content/576023/journey-biryani.html | Secondary | Kolkata biryani as an Awadhi offshoot after the 1856 exile; regional development |
| Biryani variants | Onmanorama, “Different biryanis of India” | https://www.onmanorama.com/food/features/2021/02/03/different-biryanis-india.html | Secondary | Kolkata potato; Ambur and the Arcot Nawabs; Memoni biryani |
| Biryani variants | The Better India, “History of biryani” | https://thebetterindia.com/60553/history-biryani-india | Secondary | Hyderabadi kacchi; regional rice varieties |
| Biryani variants | The News Minute, “More than one type of Hyderabadi biryani” | https://www.thenewsminute.com/article/there-s-more-just-one-type-hyderabadi-biryani-and-here-s-how-different-they-are-61085 | Secondary | Kolkata, Chennai, Thalassery and Ambur differences (Malabar and Arcot treated as broader labels) |
| Biryani origin | Global Voices, “Biryani stories” | https://globalvoices.org/2019/02/16/biryani-stories-in-search-of-the-origin-of-biryani/ | Secondary | Origin debate; Lucknowi method |
| Biryani Wikidata data | Wikidata Query Service | https://query.wikidata.org/ | CC0 data (Phase 2.3 test) | Subclass list mixing variants with proteins |
| Jollof origin | NPR, “Jollof rice: West Africans dish it up” | https://www.npr.org/sections/thesalt/2016/08/30/491380208/jollof-rice-west-africans-dish-it-up-with-a-hefty-serving-of-smack-talk | Secondary | Senegambian (Wolof) origin; rivalry |
| Jollof origin | Daily Maverick (citing Jessica Harris) | https://www.dailymaverick.co.za/article/2021-06-25-the-battle-for-the-best-way-with-west-africas-ancient-grains/ | Secondary | Name from Wolof; thieboudienne as probable original |
| Jollof origin | Quartz Africa | https://qz.com/africa/1689421/the-history-of-jollof-rice-in-west-africa-and-the-banter | Secondary | Wolof or Jolof Empire, 14th to 16th century theory |
| Jollof variants | Wikipedia, “Jollof rice” | https://en.wikipedia.org/wiki/Jollof_rice | Lead | Alternative names; competing national versions |
| Ramen regional styles | Michelin Guide, “Ramen types” | https://guide.michelin.com/en/article/features/ramen-types-guide-origin | Secondary | Sapporo miso, Hakodate shio, Asahikawa shoyu, Tokyo shoyu |
| Ramen regional styles | Japan National Tourism Organization, “5 ramen towns” | https://www.japan.travel/en/us/blog/5-ramen-towns-you-must-visit/ | Official tourism | Sapporo, Kitakata and Hakata as major styles |
| Ramen classification | Gurunavi, “Regional ramen” | https://gurunavi.com/en/japanfoodie/2018/02/regional-ramen.html | Secondary | Four tare types; Kurume as the earlier Kyushu style |
| Pho regional styles | VnExpress International | https://e.vnexpress.net/news/travel/food-recipes/hanoi-and-saigon-the-pho-divide-explained-4963497.html | Secondary | Hanoi vs Saigon; divergence after 1954 |
| Pho origin | Vietnam National Authority of Tourism, “The story of pho” | https://vietnam.travel/things-to-do/history-pho | Official tourism | Nam Định as birthplace; Hanoi |
| Pho origin | Michelin Guide, “Who invented pho” | https://guide.michelin.com/sg/en/article/travel/who-invented-vietnamese-pho | Secondary | Nam Định and Hanoi; beef pho before chicken |
| Couscous | UNESCO ICH, decision 15.COM 8.b.14 | https://ich.unesco.org/en/RL/couscous-mediterranean-01602 | Primary | Joint 2020 inscription: Algeria, Mauritania, Morocco, Tunisia |
| Ceviche | UNESCO ICH, element 01952 | https://ich.unesco.org/en/RL/ceviche-an-expression-of-traditional-peruvian-cuisine-01952 | Primary | 2023 inscription of Peruvian ceviche practices |
| Neapolitan pizza | UNESCO ICH, Art of Neapolitan “Pizzaiuolo” | https://ich.unesco.org/en/RL/art-of-neapolitan-pizzaiolo-00722 | Primary | 2017 inscription of the craft |
| Al pastor and shawarma | Wikipedia, “Al pastor” | https://en.wikipedia.org/wiki/Al_pastor | Lead | Developed from shawarma brought by Lebanese immigrants to Puebla |
| Al pastor and shawarma | CTV News, citing historian Jeffrey M. Pilcher | https://www.ctvnews.ca/world/article/how-roasted-meats-went-spinning-all-the-way-around-the-world/ | Secondary | Tacos árabes in 1930s Puebla; Ottoman origins |
| Curry as a term | Quartz India | https://qz.com/india/639435/the-indian-curry-is-merely-a-figment-of-the-british-colonial-imagination | Secondary | Umbrella term; Tamil *kari* per Alan Davidson |
| Curry as a term | NBC News | https://www.nbcnews.com/news/asian-america/it-s-not-always-curry-desi-cooks-call-change-western-n1275855 | Secondary | Colonial catch-all term |
| Laksa | National Geographic, “Deconstructing laksa” | https://www.nationalgeographic.com/travel/article/deconstructing-laksa-fusion-dish-malaysia-singapore | Secondary | Peranakan roots; many regional identities |
| Laksa | Free Malaysia Today, “Laksa wars” | https://www.freemalaysiatoday.com/category/leisure/2021/05/25/laksa-wars-6-delicious-types-of-laksa-in-malaysia | Secondary | Penang asam, Sarawak and other regional types |
| Empanadas | Google Arts & Culture, “Empanadas argentinas” | https://artsandculture.google.com/story/xgWxUeEfvXil8g | Secondary (cultural institution) | Argentine provincial styles |
| Empanadas | Wikipedia, “Empanada” | https://en.wikipedia.org/wiki/Empanada | Lead | Chilean pino, Colombian corn, Buenos Aires heritage declaration |
| Kheer, payasam, payesh | Wikipedia, “Kheer” | https://en.wikipedia.org/wiki/Kheer | Lead | Regional names; variations |
| Payesh | Veg Recipes of India, “Nolen gurer payesh” | https://www.vegrecipesofindia.com/nolen-gurer-payesh-recipe | Secondary (recipe site, facts only) | Gobindobhog rice and date palm jaggery |
| Momo origin | Smithsonian Magazine | https://www.smithsonianmag.com/travel/a-history-of-momo-the-dumpling-that-defines-nepali-cuisine-180988395/ | Secondary | Newar community; multiple origin stories |
| Momo variants | Wikipedia, “Momo (food)” | https://en.wikipedia.org/wiki/Momo_(food) | Lead | Serving styles (jhol, kothey); Newar name mamacha |
| Falafel origin | History Today, “The origin of falafel” | https://www.historytoday.com/node/54167 | Secondary | Egyptian origin; contested national claims |
| Falafel variants | Chowhound, “Falafel vs ta’ameya” | https://chowhound.com/1702705/difference-falafel-vs-taammeya | Secondary | Fava in Egypt, chickpea in the Levant |
| Kadhi variants | Wikipedia, “Kadhi” | https://en.wikipedia.org/wiki/Kadhi | Lead | Regional variants; Sindhi kadhi differences |
| Kadhi variants | Outlook Traveller, “The many lives of kadhi” | https://oteats.outlooktraveller.com/features/the-many-lives-of-kadhi-in-india | Secondary | Punjabi, Rajasthani, Sindhi (tamarind) styles |

The Phase 2.3 source table (licences, datasets and law) still applies and is not repeated here.
