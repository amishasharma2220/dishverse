# Dishverse — Phase 1: Competitor Research & V1 Requirements

*A world of flavours. A universe of recipes.*

Dec 14, 2026 · Amisha

> Repository copy, exported 22 December 2026. Master specification. Living document; phase statuses are recorded inside it.

## Summary

Dishverse is a global culinary discovery and cooking platform. Its mission: make the world's culinary knowledge accessible, discoverable and understandable to everyone.

- The opening (verified in Phase 2.1): TasteAtlas groups and ranks regional varieties, but no platform reviewed compares the regional variants of one dish side by side on shared attributes, with a cookable recipe for each. This is a finding from the platforms reviewed, not a public claim that Dishverse is the first or only platform to do it.
- **Closest competitor:** TasteAtlas, which groups regional varieties in a dish → group → variety hierarchy and hosts sourced recipes for about 7% of its dishes (none for biryani), but offers no side-by-side comparison, static recipes and uncited history notes (verified in Phase 2.1B).
- V1: a complete collection of 30 dishes (not dish families) with their genuine regional variants, about 60 to 100 recipes depending on how many variants really exist. An optional first public release of 10 dishes is allowed and does not reduce the technical V1 scope. Features: dish pages, comparison, world map, search and cooking mode. The architecture must scale to thousands of dishes and variants. AI, pantry, accounts and community wait for v2 and v3.
- **The hard part:** a clean, legally sourced ingredient and variant dataset. That dataset is also the moat.
- **Next step:** the biryani vertical slice (pipeline, schema and one live page) before full UI design.

## Competitor landscape

The market splits into four camps: big recipe libraries, cooking-utility apps, Indian recipe sites, and one food encyclopedia. None of them connects recipes to the regional variants of a dish.

| Competitor | Camp | Scale and model | What it does well | Gap Dishverse can use |
| --- | --- | --- | --- | --- |
| [Allrecipes](https://www.semrush.com/website/allrecipes.com/overview/) | Recipe library | US-centred audience; Google organic is its largest traffic source; ad-funded | Huge community-rated catalogue of everyday Western home cooking | Thin on world cuisines; no origin, history or regional context |
| [NYT Cooking](https://www.niemanlab.org/2025/09/the-new-york-times-launches-a-family-subscription-with-separate-wordles-for-everyone/) | Recipe library | Paid subscription, sold inside the NYT bundle | Tested recipes, strong editorial voice and video | Paywalled; American editorial lens; no variant comparison |
| [Cookpad](https://blog.cookpad.com/uk/switch-to-any-cookpad-region) | Community library | About 70 countries and 25 languages; free with a Premium tier | Real home-cook recipes from many countries | Recipes are siloed by region; [users complain](https://apps.apple.com/hk/app/cookpad-recipes-homemade-food/id585332633?l=en-GB) they cannot browse other regions |
| [Samsung Food](https://apps.apple.com/us/app/-/id1133637674) (formerly Whisk) | Cooking utility | 240,000 public recipes; freemium (Samsung Food+) | Recipe saving, meal plans, shopping lists, nutrition, ingredient search | A planner, not a place to learn about dishes or cuisines |
| [SuperCook](https://apps.apple.com/us/app/-/id1477747816) | Cooking utility | Indexes 11 million recipes from 18,000 sites; free | Best "cook with what you have" search | Links out to other sites; no curation, context or comparison |
| [Tarla Dalal](https://bloggers.feedspot.com/indian_vegetarian_blogs) | Indian recipes | 17,000+ vegetarian recipes; ads and membership | Depth on Indian vegetarian food, calorie and glossary pages | Vegetarian only; single-author voice; no cross-region view |
| [Hebbar's Kitchen](https://thebetterindia.com/173222/india-youtube-food-recipe-vloggers-popular) | Indian recipes | Blog plus short-video channel; ad-funded | Fast, clear 2-minute recipe videos | One version per dish; no regional or historical context |
| [TasteAtlas](https://en.wikipedia.org/wiki/TasteAtlas) | Food encyclopedia | About 10,000 dishes, drinks and ingredients; expert-written | Interactive world map of traditional dishes | Light on cookable recipes; [accused of misattributing dishes](https://jp.trustpilot.com/review/www.tasteatlas.com); groups and ranks regional varieties, but no side-by-side comparison, per-variant recipes or cooking mode (corrected in Phase 2.1) |

**A warning from the market.** [Yummly](https://plantoeat.com/blog/2024/12/yummly-is-closing-discover-the-best-meal-planning-alternative), once a top recipe search app, shut down in December 2024 after Whirlpool cut its team. A large catalogue alone did not keep it alive; a clear reason to visit matters more than size.

**Closest competitor: TasteAtlas.** It maps the world's dishes, groups regional varieties and hosts sourced recipes for a small share of them (about 7%, verified in Phase 2.1B). Dishverse’s difference is the combination: regional variants compared side by side on shared attributes, with cited history and a reviewed, interactive recipe for each, going from *what the dish is* to *how each region makes it* to *cook it now*.

## Feature comparison

Superseded by the evidence-labelled matrix in the Phase 2.1 competitor verification report. Corrected finding: TasteAtlas groups regional variants, but no platform reviewed compares them side by side on shared attributes. Everything else in v1 is table stakes done well.

| Feature | Allrecipes | NYT Cooking | Cookpad | Samsung Food | SuperCook | TasteAtlas | Indian sites | Dishverse v1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Regional variants compared side by side | No | No | No | No | No | No | No | **Yes** |
| Dish origin and history | No | Partial | No | No | No | Yes | Partial | **Yes** |
| Interactive world map | No | No | No | No | No | Yes | No | **Yes** |
| Full cookable recipes | Yes | Yes | Yes | Yes | Links out | Partial | Yes | **Yes** |
| Cooking mode (scaling, timers, checklist) | Partial | Yes | Partial | Yes (paid) | No | No | No | **Yes** |
| Search by ingredient / pantry | Partial | No | Yes | Yes | Yes | No | Partial | v2 |
| Indian ingredient names and units | No | No | Partial | Partial | No | No | Yes | **Yes** |
| Meal planning and shopping list | Partial | Partial | Yes | Yes | No | No | No | v3 |
| Nutrition per serving | Yes | Partial | No | Yes | No | No | Partial | v3 |
| User-submitted recipes | Yes | No | Yes | Yes | No | No | No | v3 |
| Free to read | Yes | No | Yes | Yes | Yes | Yes | Yes | **Yes** |

"Partial" means the feature exists but is limited, paid, or inconsistent. Ratings come from the product pages linked in the competitor table and are a first pass to verify hands-on in Phase 2.

## Gaps and differentiation

Dishverse's position: **the place that shows how one dish changes across regions, explains why, and lets you cook each version.** Four gaps support it.

1. **Variants are listed, not compared.** Variants appear as ranked lists (TasteAtlas) and editorial guides (Saveur), but no platform reviewed compares them on shared attributes with a recipe for each.
2. **Encyclopedias and cookbooks are mostly separate.** TasteAtlas explains dishes and hosts static recipes for about 7% of them; recipe sites let you cook one version but say little about where it comes from. Dishverse joins the two on one page, with a recipe for each variant.
3. **Cuisines are siloed.** Cookpad splits recipes by country community, and Western sites under-serve Asian, African and Latin American food. Dishverse is organised by dish first, so every region's version sits together.
4. **Indian kitchens are an afterthought.** Global sites mishandle names like haldi or jeera and units like katori. Dishverse's ingredient model treats them as first-class, which also sets up pantry search in v2.

**Why this is defensible.** The moat is the structured data: canonical ingredients, aliases across languages, and dish → variant → recipe links. A site can copy a page layout in a week; it cannot copy a clean, linked dataset quickly.

**What Dishverse will not compete on.** Raw catalogue size (Allrecipes, SuperCook), meal-planning utility (Samsung Food) or chef celebrity (NYT Cooking). Chasing those would put a solo project against teams of hundreds.

## Target users and journeys

V1 serves three users, with the curious home cook as the primary. All three arrive mostly from Google, so every journey starts on a dish page, not the homepage.

| User | Who they are | What they want | What they get on Dishverse |
| --- | --- | --- | --- |
| **Curious home cook** (primary) | 20 to 35, cooks a few times a week, based in India | Try a new version of a dish they already know | The variants of that dish, compared, with a recipe for each |
| **Homesick cook** | Moved cities or countries; misses a regional dish | Find *their* version, not the generic one | Regional variants with clear names and origins |
| **Food explorer** | Student, traveller or food-content fan | Learn what a cuisine or dish is about | Origin, history and the map, with a recipe to try |

### Journey 1: Compare and cook (primary)

1. Searches "Kolkata biryani vs Hyderabadi" on Google and lands on the Biryani dish page.
2. Scans the variant cards and opens the comparison view for Kolkata and Hyderabadi.
3. Sees the differences highlighted: potato and egg, a lighter spice base, a different layering method.
4. Picks Kolkata, sets servings to 4, and starts cooking mode.
5. Follows the steps with timers and ticks off ingredients as they go.

### Journey 2: Find my version

1. Searches "Thalassery biryani recipe" and lands directly on that variant. A search for "Malabar biryani" shows Thalassery under Malabar as a broader regional label, never as a synonym.
2. Reads the short origin note and checks it matches what they grew up with.
3. Saves the link or shares it in a family chat (no account needed in v1).

### Journey 3: Explore by map

1. Arrives from a social post or the homepage and opens the world map.
2. Clicks a region (for example, West Bengal) and sees its signature dishes.
3. Opens a dish, reads its story, and follows a variant into a recipe.

## V1 requirements

V1 ships 30 dishes with their genuine regional variants, about 60 to 100 recipes in total, plus the five core features: dish pages, comparison, map, search and cooking mode. A first public release of 10 dishes may come earlier, with every V1 feature working on those dishes. Counts are kept apart: dish families group related dishes, each dish has zero or more regional variants, and each published variant has at least one recipe. A dish gets only as many variants as genuinely exist; none are invented to hit a count, and a dish with no documented regional variants can still be published with one recipe. The 30 dishes are the launch collection, not the limit: the schema and pipeline must handle thousands of dishes and variants without redesign. Depth over breadth: every page should be the best result on Google for that variant.

| ID | Feature | Requirement | Done when | Priority |
| --- | --- | --- | --- | --- |
| R1 | Dish page | Pre-rendered page per dish: summary, origin, hero image, variant cards ordered by region or history, never by popularity rating | All launch dishes live; each page is static HTML | Must |
| R2 | Variant page | Region, "how it differs" note, short history with a cited source for each origin claim (contested claims labelled "debated"), full recipe, source credit, verification status | Every variant has all six fields filled | Must |
| R3 | Comparison view | Pick 2 or 3 variants; compare shared and unique ingredients, technique, flavour, texture, time, difficulty and cultural context, with a short "why they differ" explanation | Ingredient and time differences are computed from data; the "why" text is written and sourced; typical traits are labelled "typical, recipes vary"; every compared variant has its own reviewed recipe | Must |
| R4 | World map | Map of regions; click a region to see its signature dishes | Every launch dish is reachable from the map | Must |
| R5 | Search | Typo-tolerant search over dishes, variants and ingredients, with Hindi and English aliases | "biriyani" and "haldi" return correct results; server query under 100 ms and end-to-end results under 500 ms on 4G (p95) | Must |
| R6 | Cooking mode | Servings scaling, unit display, step timers, ingredient checklist, screen kept awake | Usable one-handed on a phone; Wake Lock API where supported, with a visible reminder where not | Must |
| R7 | Browse | Filter by cuisine, region, course and diet (veg, non-veg, vegan) | Filters combine and update the URL | Should |
| R8 | Attribution | Source and licence shown on every recipe | No recipe page without a source line | Must |
| R9 | SEO | schema.org Recipe markup, sitemap, social preview images | All eligible pages crawlable and indexable; all eligible recipe pages pass Google's Rich Results Test | Must |
| R10 | Performance | Fast on mid-range phones on 4G | Largest Contentful Paint under 2.5 s on dish pages | Must |
| R11 | Accessibility | Keyboard navigation, contrast, alt text, readable type | WCAG 2.1 AA on the five core templates | Must |
| R12 | Units and scaling | Ingredient-specific conversions (a cup of rice and a cup of flour weigh differently); "to taste" amounts stay unscaled; times are not scaled with servings | Converted amounts are marked approximate; scaling never changes cook times | Must |

**Out of scope for v1:** accounts and favourites, community submissions, AI assistant, pantry search, semantic search, substitutions, meal planner, nutrition, cost per serving, multilingual interface, and photo recognition. Pantry, semantic search and substitutions come in v2; the rest in v3 or later.

## Data sourcing and licensing

Updated to match the approved Phase 2.3 report (hybrid strategy). Dishverse writes its own recipe text and uses outside data only for facts and structure. In the US, a plain list of ingredients is not copyrightable, but recipes with substantial creative description can be protected, and in the EU databases have their own protection. So ingredients and quantities are learned from several sources, and every method, note and story on the site is written fresh. **Production data policy:** only commercially usable or Dishverse-owned material enters production, from the first release. Non-commercial, research-only and unverified material never does, and research use of any source must comply with that source’s own terms.

| Source | What it gives | Licence position | Use in Dishverse |
| --- | --- | --- | --- |
| Own research and writing | Recipes, methods, variant notes, history write-ups, tested-recipe photos | Owned by Dishverse | Everything readers actually read |
| Wikidata | Dish and ingredient IDs, multilingual names and aliases, links between dishes, places and cuisines | CC0 1.0 | Skeleton and aliases; every fact checked before publishing, since sample tests found wrong and missing origins |
| FoodOn | Canonical ingredient hierarchy | CC BY 4.0 | Ingredient IDs, with attribution |
| USDA FoodData Central | Nutrient data and portion weights | CC0 1.0 | Curated density table for unit conversion (R12). No nutrition engine in V1 |
| Wikimedia Commons | Documentary photos | Per file (PD, CC0, CC BY, CC BY-SA) | Dish and variant page images, checked file by file, with credit |
| Wikipedia, Wikibooks | History, context, recipe leads | CC BY-SA 4.0 | Research input only; text rewritten and cited |
| Japan MAFF, Korea data.go.kr | Regional dish records | MAFF: Public Data License 1.0 for MAFF content; Korea: listed as unrestricted | Conditional, pending licence questions; third-party recipes and photos need permission |
| IFCT 2017, INDB, FAO/INFOODS | Indian and African nutrition and recipe references | All rights reserved; no licence shown; CC BY-NC-SA 3.0 IGO | Research reference only; not in production |
| Unsplash, Pexels | Stock photos | Free licences with restrictions | Decorative images only, never as a photo of a specific dish |
| Spoonacular, Edamam, TheMealDB | Recipe APIs | Proprietary terms forbid the needed storage or publishing | Not used, including for testing |
| RecipeNLG, Recipe1M+, RecipeDB | Large scraped datasets | Research-only or no licence | Not used in V1 |
| Synthetic fixtures | Invented test dishes and recipes | Owned by Dishverse | UI and pipeline tests |

**Rules for the pipeline**

- Store source URL, licence and version, attribution text, retrieval date and allowed uses for every imported record, and show source and licence on the page (R8).
- Never scrape and republish text or photos from recipe sites, blogs or apps. Rewriting a copyrighted recipe is not a safe shortcut.
- **Source verification rule (replaces the earlier two-source rule):** each variant's ingredients and history claims are checked against at least three independent credible sources, at least one from inside the cuisine where one exists. Never fewer than two; when only two exist, the reason is recorded. Community-based evidence (a consented, recorded interview or a community publication) counts as a source, and any exception is documented. Sources that repeat one original claim count once.
- The publishing step refuses any record whose licence fails the production data policy.
- AI may help with structure, conversions and consistency checks. A person writes or substantially rewrites every published sentence, AI use is logged, and AI is never used to rewrite a source recipe.
- No NLP ingredient parser or nutrition engine in V1. Editors enter ingredients in structured form; the model keeps room for both later.
- UI and pipeline tests use original synthetic fixture data, never records from restricted datasets.
- **Model rules from Phase 2.4 (conditionally approved 22 December 2026, corrections applied):**
  - Recipe versions are immutable. A material change to ingredients, quantities, servings, temperatures, times or instructions creates a new version; non-material metadata corrections are audited. A materially changed version starts as Draft and must be verified afresh: it never inherits the verification status, editorial review, kitchen test or cultural review of the version it replaces.
  - Unresolved identities (for example kheer and payasam, jollof rice and ceebu jën, maafe and domoda) stay separate records until evidence decides.
  - Allergen status can be unknown, and a recipe is never shown as allergen-free while any line is unknown.
  - Ingredient comparison has three states: exact match, related, different.
  - Geography keeps containment, overlap, historical relationships and cultural associations apart.
  - Drafts may be saved incomplete; publishing and status changes require every rule to pass.

**Decisions recorded on 22 December 2026 (Phase 2.5 review):**

- Hyderabadi, Lucknowi, Kolkata, Thalassery and Ambur are working variant identities. Memoni stays provisional and hidden from public V1 content.
- All six biryani recipes stay Draft. Hyderabadi and Kolkata remain candidates for Source verified until their original sources have been read and reviewed.
- Claim confidence and historical status are assigned by an editor with documented evidence, not calculated from source counts.
- Broader regional labels such as Malabar and Arcot get no standalone page in V1.
- Source independence is assessed per claim.
- Source records must support books, DOI, ISBN, archives and consented interviews, not only URLs.
- Optional ingredients remain subject to editorial, allergen and food-safety checks.
- Cultural review, source verification and kitchen testing are separate processes.
- INDB licensing does not block V1 database architecture.
- Revised research and kitchen-testing estimates are approved for planning only.

**Photography rules (from Phase 2.3):**

- A recipe shows only an original photo of that recipe, or no photo.
- Wikimedia Commons photos may illustrate dish and variant pages after a reviewer checks the dish, region, licence and any people shown.
- Stock photos (Unsplash, Pexels) are decorative only and never presented as a specific dish.
- AI-generated images are always labelled as illustrations and are never shown as documentary photos or as evidence that a recipe was kitchen tested.
- Every image stores its type, source, author, licence and attribution.

**Recipe verification status**

Every recipe carries one status, shown internally and used to gate publishing. Only "Editorial reviewed" or higher goes live in v1.

| Status | Meaning |
| --- | --- |
| Draft | Recipe written, not yet checked |
| Source verified | Ingredients and history claims cross-checked against at least three independent credible sources, at least one from inside the cuisine where one exists (never fewer than two, with the reason recorded) |
| Editorial reviewed | Instructions, quantities, timings, units, food safety and originality of wording reviewed against the editorial checklist; the reviewer is recorded, and a self-review is labelled as such |
| Kitchen tested | Someone has actually cooked this version from the page and it worked; any material change creates a new recipe version, which starts at Draft and must be verified, reviewed and tested afresh |

A recipe is never labelled "Kitchen tested" unless it has really been cooked. Cross-checking sources does not prove a recipe works.

**Cultural review is recorded separately** (Phase 2.3 amendment). It is not one of the four statuses. Its values are: not reviewed, reviewed by a community member, or reviewed by a subject expert. Each review records the reviewer, their relationship to the cuisine and the date, and needs their consent to be credited. Dishverse never claims an independent or cultural review that did not happen, and an author’s own background does not count as a review of their own work.

**Data model rules**

- **Aliases vs forms.** Haldi and turmeric powder are aliases of one ingredient; fresh turmeric and turmeric powder are different forms of it. The model stores ingredient, form and alias separately.
- **Density per ingredient.** Volume to weight uses each ingredient's own conversion, because a cup of rice and a cup of flour weigh differently. Converted values are flagged approximate.
- **Non-numeric amounts.** "Salt to taste" and "a handful" are stored as qualitative amounts, never forced into numbers, and are not scaled.
- **Times do not scale.** Doubling servings scales quantities, not cooking or resting times; steps can carry a note where batch size changes timing.
- **Typical vs specific.** Variant-level traits ("potato is characteristic of Kolkata biryani") are stored as typical traits with sources, separate from any one recipe's ingredients.

**Culinary taxonomy (approved in Phase 2.1)**

- **Four levels:** dish family, dish, regional variant, recipe. Each is its own record.
- **Distinct dishes keep their identity.** Kheer and arroz con leche are separate dishes in the rice pudding family, never variants of each other. Only variants of the same dish are compared side by side.
- **Relationships are typed and extensible.** Links between dishes (for example "same family" or "related, often confused with") are stored as typed relationships, so new relationship types can be added later without redesigning the model.
- **Not in v1:** comparison across different dishes. V1 compares variants of one dish only.

Legal position (Phase 2.3, not legal advice): India has no separate database right, and compilations are protected when their selection or arrangement shows skill, judgement and minimal creativity (*Eastern Book Company v. D.B. Modak*). No Indian case on recipe copyright specifically was found. Dishverse follows the stricter safe method described above.

## Launch collection (10 dishes provisionally approved; 30-dish editorial backlog approved)

Proposed in the [Phase 2.4 report](../research/phase-2.4-culinary-taxonomy.md) on 18 December 2026. On 22 December 2026 the 10-dish initial collection was provisionally approved, for public release only once every gate passes, and the 30 dishes were approved as a working editorial backlog, not a launch commitment. Regional variants are provisional until researched.

**Initial 10-dish release** (7 macro-regions, about 27 to 36 recipes): biryani, kheer, momo, ramen, pho, pizza, falafel, jollof rice, empanadas, arroz con leche.

**Remaining 20 for the complete V1 collection** (about 44 to 61 more recipes, 71 to 97 in total):

| Region | Dishes |
| --- | --- |
| South Asia | Dosa, sambar, khichdi, kadhi, pulao, chole, samosa, haleem |
| East Asia | Bibimbap |
| Southeast Asia | Laksa, adobo |
| Middle East and Central Asia | Kibbeh, manti |
| Africa | Couscous, egusi soup, maafe |
| Latin America | Tamales, ceviche |
| Europe and North America | Goulash, cheesecake |

**Coverage of the full 30:**

| Region | Dishes | Share |
| --- | --- | --- |
| South Asia | 11 | 37% |
| Africa | 4 | 13% |
| Latin America | 4 | 13% |
| Southeast Asia | 3 | 10% |
| Middle East and Central Asia | 3 | 10% |
| Europe and North America | 3 | 10% |
| East Asia | 2 | 7% |
| Oceania | 0 | First expansion, with community partners |

These replace the earlier 15 Indian and 15 international split with catalogue-wide coverage targets.

**Deferred:** curry (as a broad English word, an umbrella term; specific dishes named curry may be assessed on their own evidence), generic dal, paratha, the kebab and shawarma family, lasagna, bread pudding, tacos, fried rice, paella, rajma, kachori, halwa and ladoo. Reasons are in the Phase 2.4 report.

*The earlier candidate list and overlap notes below are kept for history only. They are superseded by the collection decided on 22 December 2026, recorded above.*

The candidate list has 30 dish families, 15 Indian and 15 global. It is not approved yet: each family needs research to confirm its regional variants are real and well documented.

**Indian (15):** biryani, dal, khichdi, dosa, sambar, chole, rajma, kadhi, paratha, samosa, kachori, kheer, halwa, ladoo, pulao.

**Global (15):** pizza, ramen, dumplings, tacos, fried rice, noodle soup, paella, lasagna, kebab, shawarma, pancakes, cheesecake, bread pudding, couscous, jollof rice.

**Flagged for review.** Six entries overlap or have weak variant stories. Since comparison is the signature feature, every launch family should have variants worth comparing.

| Dish | Issue | Suggested change | Decision |
| --- | --- | --- | --- |
| Ramen + Noodle soup | Ramen is one noodle soup; two families overlap | Make Noodle soup the family (ramen, pho, laksa, thukpa); free one slot |  |
| Kebab + Shawarma | Shawarma belongs to the spit-roast kebab family (doner, gyro, al pastor) | Merge into Kebab; free one slot |  |
| Lasagna | Few documented regional variants | Swap for Curry (Indian, Thai, Japanese, Caribbean) |  |
| Bread pudding | Weak variant story | Swap for Empanadas (Argentine, Chilean, Colombian, Filipino), which also adds Latin America |  |
| Kheer | Strongest cross-border family on the list | Show as Rice pudding (kheer, payasam, arroz con leche, sütlaç, firni) |  |
| Biryani + Pulao | Close relatives that readers confuse | Keep both, and link them on each other's pages as a comparison |  |

**Approved in Phase 2.1:** rice pudding, kebab and noodle soup are dish families containing distinct dishes, not single dishes with variants. The collection was settled in Phase 2.4, as recorded above.

The two freed slots could go to Flatbread (naan, pita, tortilla, injera) and one more African family, since Africa currently has only couscous and jollof rice.

## Success metrics, risks and open decisions

**Metrics for the first 3 months after launch** (starting targets; adjust once real traffic arrives)

| Metric | Why it matters | Starting target |
| --- | --- | --- |
| Dish pages indexed by Google | Search is the main way in | All eligible pages crawlable and indexable (indexing itself is Google's decision) |
| Comparison view opened | Proves the core idea is used | 1 in 5 dish-page visits |
| Cooking mode started | Shows people actually cook, not just read | 1 in 10 variant-page visits |
| Returning visitors | Signals a reason to come back | 15% of visitors within 30 days |

**Risks**

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Writing 100 good recipes takes longer than building the site | Launch slips | Start content in parallel with the vertical slice; begin with 10 dishes if needed |
| Regional attributions are disputed (a public criticism of TasteAtlas, per Phase 2.1) | Credibility | Cite sources on every origin claim; allow "debated" notes |
| Ingredient normalisation is messier than expected | Comparison and search break | Build the alias table first and test it on the biryani slice |
| Thin pages get ignored by Google | No traffic | Fewer, deeper pages; Recipe markup on every variant |
| Licence terms of a seed source change | Data must be removed | Keep source and licence per record so any source can be dropped cleanly |

**Phase 2: data feasibility and technical foundation**

Phase 1 is provisionally approved with the refinements above. Phase 2 runs as seven tasks, each reviewed before the next starts.

- [x] **2.1 Competitor verification:** hands-on review of TasteAtlas and the other platforms; confirm or correct the comparison table. Complete and approved 15 December 2026 (2.1 and 2.1B)
- [x] **2.2 Brand availability:** Dishverse domains, trademark search and existing products with the name. Complete and approved 18 December 2026
- [x] **2.3 Data sources:** API access, dataset quality, licences, coverage and cost; Indian copyright position on recipes. Conditionally approved 18 December 2026 with ten amendments, applied in the Phase 2.3 report and this spec
- [x] **2.4 Culinary taxonomy:** define dish family, dish, variant, recipe, region, ingredient, form and alias; approve the launch collection. Approved and closed 22 December 2026, after ten corrections and five final corrections
- [x] **2.5 Biryani research:** up to six regional variants, each taken only as far as its evidence supports. Conditionally approved for engineering purposes 22 December 2026; publication requirements carried forward
- [x] **2.6 Database architecture:** ER diagram, PostgreSQL schema, constraints, indexes and migrations. Approved as the development baseline 23 December 2026, after the Phase 2.6B integrity pass (51 tables, 154 regression and 5 concurrency checks)
- [ ] **2.7 Vertical slice:** pipeline, dish page, comparison, map, search and cooking mode for biryani. Started 23 December 2026, in milestones reported one at a time

**Decisions recorded on 22 and 23 December 2026 (Phase 2.6B review)**

- Phase 2.6B is the development baseline: normalized schema, three schemas (`content`, `pub`, `audit`), the approved stack.
- Database backups go to encrypted private cloud storage; database dumps are never committed.
- Editorial work uses local TypeScript command-line scripts with a restricted editor role.
- Search thresholds are tuned with representative queries during the vertical slice.
- Vegetarian excludes egg; recipes containing egg are disclosed separately.
- Only ingredients in approved public content are searchable, and ingredient results link to recipes.
- PostgreSQL 16, matching the tested environment, subject to verification on Neon.
- The destructive test runner runs only against isolated, disposable test databases.

### Brand decisions (approved 18 December 2026)

| Decision | Choice | Reason |
| --- | --- | --- |
| Name | Dishverse, written as one word with a capital D only | No blocking trademark, business or domain conflict found in Phase 2.2 |
| Primary domain | dishverse.app | Dishverse is a global culinary platform, not only an Indian recipe site |
| Social handle | @dishverseapp on every platform, display name “Dishverse” | @dishverse is taken on Instagram, YouTube, Pinterest and X |
| Code home | github.com/amishasharma2220/dishverse | The GitHub username “dishverse” is taken |

Nothing has been bought, registered or reserved. Domains, accounts and usernames wait for separate approval.

**Mandatory pre-launch checks.** Complete both before any public launch or significant spending on branding:

- [ ] Search IP India’s public trademark search for DISHVERSE and close variants in classes 41 and 42.
- [ ] Recheck the US DASHVERSE application (serial 50031850) for its current status and any opposition risk.
