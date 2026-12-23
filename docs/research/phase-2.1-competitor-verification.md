# Dishverse — Phase 2.1: Competitor Verification

Dec 14, 2026 · Amisha

> Repository copy, exported 22 December 2026. Status: approved 15 December 2026.

## Summary

After the 2.1B follow-up, the finding holds but is narrower: no platform reviewed compares a dish's regional versions on shared attributes with a reviewed recipe for each. TasteAtlas is a stronger competitor than the first pass showed.

- **TasteAtlas has a variant hierarchy and hosts recipes.** Parent dishes list "Types of" with sub-groups (dish, group, variety), and 894 sourced recipes sit on dish pages. But only about 7% of dishes have one (none for biryani, kheer or arroz con leche), recipes are static text with no scaling or timers, history carries no citations, and there is no side-by-side view.
- **The dish tests confirm the pattern.** Across pizza, ramen, dumplings, empanadas and rice pudding, TasteAtlas and editorial guides reach "related, described variants"; RecipeTin, Cookpad and BBC Good Food treat versions as unrelated recipes.
- **International platforms do not change the picture.** Japan's government database of 1,365 regional dishes with sourced recipes is the strongest find, but it is organised by prefecture, not by dish variant.
- **UI lessons are concrete.** Recipe cards sit far down the page on mobile (about 13 screens on RecipeTin), sticky ads and consent walls are common, and most first-screen tap targets are under 44 px.
- **Remaining gaps are minor.** Mobile screenshots could not be captured; Allrecipes, NYT Cooking and the app-based platforms remain unverified.

**Status: Phase 2.1 and 2.1B approved on 15 December 2026; competitor verification is complete**. Dishverse's claim is the combination: structured comparison of variants plus a reviewed, sourced recipe for each compared variant, built on the approved four-level taxonomy.

## Method and evidence rules

Research date: 14 December 2026. Fourteen named platforms were reviewed, plus a search for lesser-known sites with culinary maps or dish relationships. The test plan used six dishes (biryani, pizza, ramen, rice pudding, dumplings and empanadas), but coverage was uneven: the first pass tested biryani on most platforms, and the follow-up (Phase 2.1B) added the other five on the platforms listed in the dish test section. Untested combinations are marked as such.

**How pages were checked.** Public pages were opened and read as text. Where a page could not be opened (paywall, block or sign-in), the feature is marked *unverified*, never *absent*.

**Labels used in this report**

| Label | Meaning |
| --- | --- |
| Verified | Seen on a page opened during this research; URL given |
| Reported | Stated by the platform's own store listing or a third-party source, not seen directly |
| Unverified | Could not be checked (paywall, sign-in, app-only, page blocked) |
| Assumption | Reasoned inference; flagged as such |

**How variant handling is graded.** For each test dish, a platform is placed on a four-step scale:

1. **Unrelated recipes:** versions appear as separate search results with no link between them.
2. **Grouped:** versions share a category, tag or collection page, but nothing explains how they differ.
3. **Related dishes:** versions link to each other as distinct dishes, with some context on each.
4. **Directly comparable:** versions can be viewed side by side on shared attributes.

## Standardized dish test: first pass (partly superseded)

> **First-pass research, 14 December 2026.** Where this table differs from the 2.1B sections, 2.1B wins. Superseded: TasteAtlas hosts sourced recipes for about 7% of dishes (none for biryani), and its variants form a dish → group → variety hierarchy; Serious Eats's ramen guide was verified in a browser. See "TasteAtlas deep investigation" and "Follow-up dish tests".

No platform checked reached level 4 (directly comparable). TasteAtlas and editorial guides such as Saveur reach level 3: they name regional variants, link them and describe each. Recipe sites stay at levels 1 and 2. Several platforms could not be tested dish by dish and are marked unverified.

| Platform | Biryani | Other test dishes | Highest level seen | Evidence |
| --- | --- | --- | --- | --- |
| [TasteAtlas](https://www.tasteatlas.com/best-rated-biryani-varieties-in-the-world) | 3: ranked list of 10 varieties, each linking to its own dish page, region and restaurants; no recipe, no side-by-side | Dumplings 3 ([ranked lists](https://www.tasteatlas.com/best-rated-dumplings-in-china) by country and region); empanadas 3 and rice pudding 3 ([variety rankings](https://www.tasteatlas.com/best-rated-empanadas-varieties-in-the-world)); pizza and ramen not checked | 3 | Biryani verified; dumplings, empanadas, rice pudding reported from search pages |
| [Saveur](https://www.saveur.com/south-asian-indian-biryani-guide) (editorial, not on the named list) | 3: guide to about 12 regional styles with rice, technique and spice notes; only Hyderabadi clearly links to a recipe; no table | Not checked | 3 | Verified |
| [Tarla Dalal](https://www.tarladalal.com/recipes-for-Biryanis-Veg-Biryani-Collection-222) | 2: "Biryani recipes across India" collection; vegetarian only | Not checked | 2 | Reported (search snippet) |
| [Indian Healthy Recipes](https://www.indianhealthyrecipes.com/chicken-biryani/) (Indian site, not on the named list) | 2: "More biryani recipes" links Hyderabadi, Chettinad and dum versions; compares only its own two cooking methods | Not checked | 2 | Verified |
| [Hebbar's Kitchen](https://hebbarskitchen.com/cuisines/hyderabad/) | 2: biryani posts tagged by cuisine (e.g. Hyderabad, Chettinad); mostly vegetarian versions | Not checked | 2 | Reported (category pages) |
| BBC Good Food | 2: biryani [collection pages](https://www.bbcgoodfoodme.com/collections/ramadan-recipes/page/14) of quick and fusion versions; no regional framing | Not checked | 2 | Reported (Middle East edition) |
| [RecipeTin Eats](https://www.recipetineats.com/biryani/) | 1: one chicken biryani; names "Hyderabad-style" but links no variants | Rice pudding 1: one [cinnamon rice pudding](https://www.recipetineats.com/creamy-cinnamon-rice-pudding/comment-page-5/) | 1 | Biryani verified |
| [Cookpad](https://cookpad.com/us/recipes/10693994) | 1: thousands of user recipes (Bombay, Sindhi, pressure-cooker) with no grouping | Not checked | 1 | Reported (recipe pages) |
| Tasty | 1: individual recipes such as [Bombay biryani](https://www.dashofchef.com/recipes/how-to-make-the-best-bombay-biryani-tasty-8246) and fusion biryani arancini | Not checked | 1 | Reported (via a mirror site) |
| Serious Eats | 1: separate biryani recipes (e.g. [lamb or chicken](https://www.eatyourbooks.com/library/recipes/1259384/lamb-or-chicken-biryani), shrimp) | Not checked | 1 | Reported (via an index site) |
| [TheMealDB](https://themealdb.com/documentation) | Meals carry a single "area"; the API documents no variant or related-dish links | Same for all dishes | 1 | Verified (documentation) |
| Allrecipes | Unverified: pages could not be opened | Unverified | Unverified | None |
| NYT Cooking | Unverified: paywalled; biryani recipes exist (e.g. one-pot vegetable biryani) | Unverified | Unverified | Recipe existence reported |
| Samsung Food, SuperCook | Unverified: app and aggregator results need sign-in or live search | Unverified | Unverified | None |
| Spoonacular | Classifies recipes by cuisine; no documented variant links | Same for all dishes | 1 (assumption) | Reported (third-party API listings) |

**Biggest correction to Phase 1.** TasteAtlas *does* group regional variants and links them as related dishes, for many dish families. What it does not do is put variants side by side on shared attributes, or attach a recipe to each one: recipes exist for about 7% of its dishes (see the deep investigation).

## TasteAtlas deep investigation (2.1B)

TasteAtlas is closer to Dishverse than the first pass found. It has a three-level variant hierarchy and hosts full recipes for some dishes. It still has no side-by-side comparison, recipes exist for only a small share of dishes, and history notes carry no citations. All findings below were verified in a browser on 14–15 December 2026.

**Dish pages.** A dish page (e.g. [Hyderabadi biryani](https://www.tasteatlas.com/hyderabadi-biryani)) shows: alternative names (including Hindi script), a prose description with history, region with flag, key-ingredient chips with alternatives ("chicken OR mutton"), an audience rating, and tabs for Overview, Where to eat and Comments. A Recipe tab appears only when a recipe exists. Below sit restaurant recommendations quoting food critics, related videos, "Other biryani varieties", "Similar rice dishes" and "More from Hyderabad & Southern India".

**Variant hierarchy.** Parent pages such as [Biryani](https://www.tasteatlas.com/biryani) and [Empanadas](https://www.tasteatlas.com/empanadas) have a "Types of" section with sub-groups. Empanadas lists Argentinian empanadas as a group containing Tucumanas, Cordobesa, Catamarqueña and Arabian empanadas, alongside Chilean, Galician and Bolivian salteñas. Biryani groups Malabar chicken biryani and Thalassery biryani under Malabar biryani. So TasteAtlas models dish → group → variety, not a flat list.

**Inconsistent links.** On the Hyderabadi biryani page, Kolkata biryani appears under "Similar rice dishes" (rating n/a) but not under "Other biryani varieties", and the Biryani parent page does not list it among its types.

**Recipes.** Recipes are hosted on TasteAtlas at `/<dish>/recipe`, not linked out. The [recipe database](https://www.tasteatlas.com/recipes) lists 894 "authentic" recipes, said to come from old cookbooks and official bodies that protect regional dishes. The site footer counts 12,418 traditional dishes, so roughly 7% of dishes have a recipe.

| Test dish page | Recipe on TasteAtlas? |
| --- | --- |
| Empanadas, Empanadas Tucumanas | Yes (both show the Tucumán recipe) |
| Pizza, Pizza Napoletana | Yes (Pizza Napoletana shows the Margherita recipe) |
| Ramen, Tonkotsu ramen | Yes |
| Jiaozi, Xiaolongbao (dumplings) | Yes |
| Biryani, Hyderabadi biryani | No (recipe URL returns "page not found") |
| Kheer, Arroz con leche, Rizogalo (rice puddings) | No |
| Empanadas chilenas | No |

**Recipe format** (verified on the [Empanadas Tucumanas recipe](https://www.tasteatlas.com/empanadas/recipe) and [Pizza Napoletana recipe](https://www.tasteatlas.com/pizza-napoletana/recipe)):

- Title "Authentic … Recipe", region, cooking tips, food and wine pairings, prep, cook and total time, rating.
- A provenance note naming the authority: Tucumán's provincial tourism body for the empanadas, the Associazione Verace Pizza Napoletana for the pizza.
- Ingredients with metric and imperial amounts written side by side; fixed servings (8 and 10).
- Numbered steps ("Step 1/12"). No servings scaler, unit switch, timers or ingredient checklist were found on the page.
- A quality slip: steps 7 and 8 of the Tucumán recipe are identical.
- A parent dish can borrow a variant's recipe: "Empanadas" serves the Tucumán recipe and "Pizza Napoletana" serves the Margherita recipe.

**Geography.** A full-screen [world map](https://www.tasteatlas.com/map) (Mapbox and OpenStreetMap) shows dish photos clustered by region with counts; dish pages link to their region, and restaurant lists filter by "near me", world or city.

**Comparison.** None. Variety lists are ordered by audience rating; no view shows two variants' ingredients or methods side by side.

**History and sources.** Dish text uses hedged phrasing ("it is said", "believed", "often linked") and the pages checked show no citations or reference list. Recipes do name their source authority. The Biryani page title attributes the dish to Iran, while its text links origins to Persian influences brought to India by the Mughals and its region chips show both Iran and Northern India: an example of how contested origins are flattened into one label.

**Screenshots (desktop, 14–15 December 2026).** Screenshots of third-party sites are kept in the private working document, not in this public repository.

&#91;image: TasteAtlas Empanadas dish page: photo carousel, serif title, region chip\]

&#91;image: TasteAtlas Empanadas Tucumanas recipe page: tabs, title, region, pairings\]

&#91;image: TasteAtlas Authentic Recipes index: search, category filters with counts\]

&#91;image: TasteAtlas world map: dish photos clustered by region with counts\]

## Follow-up dish tests (2.1B)

The five remaining dishes confirm the biryani pattern: TasteAtlas and editorial guides reach level 3 (related, described variants), recipe sites stay at level 1, and nobody reaches level 4. Levels use the scale in the method section.

| Platform | Pizza | Ramen | Dumplings | Empanadas | Rice pudding | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| TasteAtlas | 3: [96 varieties ranked](https://www.tasteatlas.com/best-rated-pizza-varieties-in-the-world); recipe for Pizza Napoletana | 3: [39 varieties ranked](https://www.tasteatlas.com/best-rated-ramen-varieties-in-the-world); recipes for ramen and tonkotsu ramen | 3: [lists by country](https://www.tasteatlas.com/best-rated-dumplings-in-china); recipes for jiaozi and xiaolongbao | 3: "Types of empanadas" with groups; Tucumán recipe | 3: [ranked list](https://www.tasteatlas.com/best-rated-rice-puddings-in-the-world); kheer, arroz con leche, rizogalo pages, none with a recipe | Verified in browser (recipes, empanadas, kheer pages); lists reported from search pages |
| Serious Eats | 2: separate dough recipes for Neapolitan and New York styles in a [pizza roundup](https://www.aol.com/articles/12-homemade-pizza-recipes-better-190000819.html) | 3: [ramen guide](https://www.seriouseats.com/the-serious-eats-guide-to-ramen-styles) by broth, oils, noodles, toppings and three regional styles (Tokyo, Sapporo, Hakata), linking a few recipes | Not checked | Not checked | Not checked | Ramen verified in browser; pizza reported |
| RecipeTin Eats | 1: only a lunchbox pizza bread surfaced; no regional styles found | 1: weeknight [ramen noodles](https://www.recipetineats.com/asian-beef-and-noodles/comment-page-5/), not regional | 1: [siu mai](https://www.recipetineats.com/siu-mai-shumai-steamed-dumplings/comment-page-4/) | 1: one [beef empanadas](https://www.recipetineats.com/beef-empanadas/) recipe | 1: one cinnamon rice pudding | Reported (search pages) |
| Cookpad | Not checked | Not checked | Not checked | 1: [158 user recipes](https://cookpad.com/eng/rl/empanadas), mostly fusion (corn and cheese, paneer), no regional grouping | Not checked | Verified in browser |
| BBC Good Food | Not checked | Not checked | Not checked | 1: [search](https://www.bbcgoodfood.com/search?q=empanadas) returns 25 results, five of them empanadas, none named by region | Not checked | Verified in browser |
| Allrecipes | Unverified | Unverified | Unverified | Unverified | Unverified | Pages not reached; no evidence either way |
| Editorial guides | 3: style guides from [Great British Chefs](https://www.greatbritishchefs.com/features/guide-to-pizza-styles), MasterClass, Tasting Table | 3: [Tasting Table](https://www.tastingtable.com/1165374/types-of-ramen-explained/), [Michelin](https://guide.michelin.com/sg/features/know-your-ramen-10-types-and-where-they-come-from/news), [Just One Cookbook](https://www.justonecookbook.com/?p=63931) | Not checked | 3: Argentine province-by-province guides (see international section) | 2: [SBS world-of-rice-pudding](https://www.sbs.com.au/food/article/world-of-rice-pudding-recipes/aux4ogscn) recipe collection | Reported |

**Closest thing to a direct comparison found:** the [Wikibooks Cookbook empanada page](https://en.wikibooks.org/wiki/Cookbook:Empanada) gives an Argentine and a Chilean filling on one page and explains how they differ (more onion, no cinnamon or cloves in the Chilean *pino*). It is two fillings in prose, not a structured comparison, but it is openly licensed, which matters for Phase 2.3.

## Platform reviews

> **First-pass reviews, 14 December 2026.** The TasteAtlas, Serious Eats, Cookpad and BBC Good Food entries are updated by the 2.1B sections above; where they differ, 2.1B wins. Entries still marked unverified stay unverified.

Each entry covers the 14 criteria where evidence exists; anything not listed was not observable and is in the limitations section. Tags show the evidence level.

### TasteAtlas

- **What it is:** a world food encyclopedia with an [interactive map](https://en.wikipedia.org/wiki/TasteAtlas) of about 10,000 dishes, drinks and ingredients (reported).
- **Variants:** ranked "varieties" lists per dish family (biryani has 10). Each entry shows a rating, region with flag, short description, restaurants and a link to its own dish page (verified).
- **Comparison:** none side by side; the list is ordered by audience rating, not by attributes (verified).
- **Recipes:** none on the variety list, but 894 hosted recipes with named sources sit on individual dish pages (verified in 2.1B; see the deep investigation).
- **Trust:** the ranking discloses its method, counting 543,516 of 825,153 ratings as legitimate (verified). Users publicly dispute some origin claims ([reviews](https://jp.trustpilot.com/review/www.tasteatlas.com)).
- **Model:** no paywall seen; login, quizzes, merchandise (verified). Ads not confirmable from text.
- **Lesson:** strongest on discovery and maps; weakest on cooking. Dishverse should not compete on rankings or map coverage.

### Allrecipes

- **Reported:** a [servings scaler and Cook Mode](https://eathealthy365.com/a-users-guide-to-the-allrecipes-app/) in the app; a US-centred audience with Google search as its top traffic source.
- **Unverified:** all page structure, search filters and variant handling; pages could not be opened.
- **Lesson:** scale comes from community ratings, not structure. Not a model for variants.

### NYT Cooking

- **Reported:** paid subscription inside the NYT bundle; recipes exist for the test dishes.
- **Unverified:** everything behind the paywall, including cooking tools and any related-recipe links.

### Cookpad

- **What it is:** a user-recipe community in about [70 countries and 25 languages](https://blog.cookpad.com/uk/switch-to-any-cookpad-region) (reported).
- **Variants:** user recipes for Bombay, Sindhi and other biryanis exist, but as unrelated entries (reported).
- **Trust:** quality varies by author; "Cooksnaps" (photos from people who cooked it) act as social proof (reported).
- **Model:** free with a Premium tier that ranks popular recipes first (reported).
- **Lesson:** Cooksnaps are a good, lightweight "someone cooked this" signal.

### Samsung Food

- **What it is:** a planner and recipe saver with [240,000 public recipes](https://apps.apple.com/us/app/-/id1133637674), ingredient search in 26 languages, cuisine and diet filters (reported).
- **Cooking tools:** guided cooking mode, timers and oven control; smart customisation is paid (Samsung Food+) (reported).
- **Variants:** none documented. AI "fusion" adaptation exists ([Samsung](https://news.samsung.com/ca/samsung-announces-global-launch-of-samsung-food-an-ai-powered-personalized-food-and-recipe-service)) (reported).
- **Lesson:** sets the bar for cooking mode; Dishverse should match the basics, not the planner.

### SuperCook

- **What it is:** pantry search over [11 million recipes from 18,000 sites](https://apps.apple.com/us/app/-/id1477747816) in 20 languages, with 2,000+ pantry ingredients and voice entry (reported).
- **Gap:** it links out; no curation, context or variants (reported).
- **Lesson:** a strong reference for Dishverse's v2 pantry feature.

### Tarla Dalal

- **What it is:** 17,000+ Indian vegetarian recipes, with glossary, calorie and health-condition categories (reported).
- **Ingredients:** every ingredient links to a glossary page with Indian names, e.g. [cloves (laung / lavang)](https://www.tarladalal.com/biryani-veg-hyderabadi-biryani-2226r) (reported).
- **Variants:** a "biryani recipes across India" collection; no comparison (reported).
- **Lesson:** the bilingual glossary is the model for Dishverse's alias table.

### Hebbar's Kitchen

- **What it is:** Indian recipes with short videos, browsable by cuisine (e.g. Hyderabad) and ingredient, also published in Kannada (reported).
- **Variants:** mentions that biryani changes by region and community, but each recipe stands alone (reported).
- **Lesson:** fast video and clean categories; no context layer.

### Serious Eats

- **Reported:** separate biryani recipes (lamb or chicken, shrimp) and long technique write-ups.
- **Unverified:** page tools and any variant linking; pages were not opened directly.

### RecipeTin Eats

- **Verified on the [biryani page](https://www.recipetineats.com/biryani/):** servings scaler, metric and US amounts side by side, Cook Mode (screen stays awake), ingredient checkboxes, print, 4.96 rating from 318 votes; no timers or nutrition panel.
- **Variants:** names "Hyderabad-style" but links no other versions; history is personal rather than regional.
- **Attribution:** credits restaurants, books and videos as inspiration, without naming a traditional source.
- **Lesson:** excellent recipe card; the context layer is thin.

### BBC Good Food

- **Reported:** [17,000+ recipes](https://apps.apple.com/us/app/id533785308) created and tested by the magazine's team; Cook Mode, difficulty rating and nutrition on every recipe; the app is ad-free on subscription.
- **Variants:** biryani appears in collections without regional framing (reported).
- **Lesson:** "tested by our team" is a strong trust claim; Dishverse's "Kitchen tested" status should mean the same.

### Tasty

- **Reported:** video-first recipes, including Bombay biryani and fusion dishes such as biryani arancini.
- **Unverified:** site tools; pages were seen only through a mirror.

### TheMealDB

- **Verified in [documentation](https://themealdb.com/documentation):** search by name, filter by one ingredient, category or area; multi-ingredient filters need the paid supporter key; public apps should use a supporter production key.
- **Gap:** no variant or related-dish fields documented.
- **Lesson:** fine as seed data; useless for relationships.

### Spoonacular

- **Reported:** a points-based API with recipe search, ingredient parsing, unit conversion and cuisine classification. Free-tier quotas conflict across sources ([50](https://freeapihub.com/apis/spoonacular-api) vs [150](https://matrix-db-api-directory.pages.dev/api/spoonacular) points a day), and one source says the free plan needs a backlink.
- **Lesson:** useful for unit conversion and nutrition later; confirm terms on the official pricing page in Phase 2.3.

## Lesser-known platforms

Regional comparison is not new as *content*: editorial explainers and maps already cover it. What was not found is comparison as a *structured product feature* tied to recipes.

| Platform | What it offers | Relevance to Dishverse |
| --- | --- | --- |
| [Saveur biryani guide](https://www.saveur.com/south-asian-indian-biryani-guide) | Regional styles described with rice, technique and spices | Closest content to Dishverse's comparison, but as an article with one recipe link |
| [MasterClass](https://www.masterclass.com/articles/easy-chicken-biryani-recipe) | One recipe plus 11 regional biryani styles listed | Same pattern: a list beside a single recipe |
| [VinePair pizza map](https://vinepair.com/articles/regional-pizza-styles-us-map/) | Map of 15+ US regional pizza styles | Proves the "styles on a map" format works for a single dish |
| [Tasting Table](https://tastingtable.com/category/world-cuisines/) | Many "X vs Y: what's the difference" articles (e.g. Japanese vs Korean fried chicken) | Shows demand for difference explainers; no data, no recipes per side |
| [Gastro Obscura](https://www.atlasobscura.com/articles/about-gastro-obscura) | Database of unusual foods and a guide to 700+ places to eat | Discovery and storytelling, not cooking |
| [CountryReports recipes](https://countryreports.org/recipes) | 1,564 recipes across 205 countries, some behind a premium tier | Organised by country, not by dish; no variants |
| Wikipedia | Lists of local varieties per dish, e.g. [24 biryani varieties](https://www.wikiwand.com/en/articles/Biryani) and a biryani-vs-pulao section | The best open map of dish families; a research input for the taxonomy |
| [Google Arts & Culture: Empanada Atlas](https://artsandculture.google.com/story/wwWxyOeNKB4y7g) | Region-by-region stories of Argentine empanadas | Strong cultural content for one family; no recipes or comparison |

No site was found that lets a reader pick two or three variants of one dish and see their ingredients, technique and time compared from data. This is a finding of this search, not proof that none exists.

## International platforms (2.1B)

The strongest non-English find is a Japanese government database of regional dishes with sourced recipes, but it is organised by prefecture, not by dish variant. No Japanese, Spanish or Hindi-language platform found offers structured side-by-side comparison of a dish's regional versions.

| Platform | Language | What it offers | Relevance |
| --- | --- | --- | --- |
| [Japan MAFF "Uchi no kyōdo ryōri"](https://www.maff.go.jp/j/keikaku/syokubunka/k_ryouri/about/index.html) | Japanese | Government database of [1,365 regional dishes](https://www.maff.go.jp/kyusyu/syokuryou/syokubunka/attach/pdf/mm_b.number-60.pdf) across all 47 prefectures, each with history, recipe and a named recipe provider; recipes are noted as varying by area and household | Closest model for sourced regional recipes; browse is by prefecture, so a dish's versions are not compared. Licence unverified |
| Shin-Yokohama Ramen Museum map (via [Serai](https://serai.jp/gourmet/1209309)) and [nippon.com](https://www.nippon.com/ja/japan-topics/c13806/) | Japanese | Regional ramen map; each style described by noodle, broth and tare. Nippon.com cites about 200 regional ramen types (Japan Ramen Association) | Attribute-style descriptions, in articles, without recipes |
| [Delish Kitchen](https://delishkitchen.tv/curations/6766) | Japanese | Curated regional (kyōdo ryōri) video recipes by prefecture, with time, calories and a cost estimate per recipe | One version per dish; strong recipe-card model |
| Argentine media: [Meteored](https://www.meteored.com.ar/noticias/ocio/ruta-de-las-empanadas-guia-completa-recetas-segun-cada-provincia-argentina-turismo.html), [Diario Uno](https://www.diariouno.com.ar/sociedad/dia-internacional-la-empanada-como-se-preparan-acuerdo-cada-provincia-la-argentina-n1309809), [Billiken](https://billiken.lat/mi-pais/por-que-las-empanadas-argentinas-cambian-segun-la-provincia/) | Spanish | Province-by-province empanada guides; Diario Uno lists filling and dough for each province | Attribute lists per province, but in articles; no structured comparison |
| [Tarla Dalal biryani collection](https://tarladalal.com/recipes-for-main-rice-delicacies-biryanis-222) | Hindi and Gujarati versions | 53 biryani recipes across India, with Hindi and Gujarati pages | Bilingual, but a collection, not a comparison |
| Hindi-language search | Hindi | Results were mostly English-language articles; no Hindi-first recipe platform with regional structure was found | Gap noted; search may have missed app-only platforms |

## Corrected feature matrix

This replaces the Phase 1 matrix. V = verified on a page, R = reported by the platform or a third party, — = not present where checked, ? = unverified.

| Feature | TasteAtlas | Allrecipes | NYT Cooking | Cookpad | Samsung Food | SuperCook | Tarla Dalal / Hebbar's | RecipeTin | BBC Good Food | Dishverse v1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Regional variants grouped and linked | **V (dish, group, variety)** | ? | ? | — V | ? | — R | R (collections) | — V | — V (search) | Yes |
| Variants compared side by side on attributes | — V | ? | ? | ? | ? | ? | ? | — V | ? | Yes |
| Dish origin and history | V | ? | ? | ? | ? | — R | R (brief) | — V (personal) | ? | Yes |
| Interactive map | V | ? | ? | ? | ? | ? | ? | ? | ? | Yes |
| Full recipe on the variant | Partial V (about 7% of dishes) | R | R | R | R | Links out | R | V | R | Yes |
| Servings scaling | — V | R | ? | ? | R (paid) | — | ? | V | ? | Yes |
| Cook mode (screen awake) | — V | R | ? | ? | R | — | ? | V | R | Yes |
| Step timers | — V | ? | ? | ? | R | — | ? | — V | ? | Yes |
| Ingredient checklist | — V | ? | ? | ? | ? | — | ? | V | ? | Yes |
| Indian ingredient names | ? | ? | ? | ? | ? | ? | R (glossary) | Partial V | ? | Yes |
| Ingredient or pantry search | — | ? | ? | R | R | R | ? | ? | R | v2 |
| Nutrition | — | ? | ? | ? | R | — | R (Tarla Dalal) | — V | R | v3 |
| Source credit on recipes | Authority named on recipes (V); no citations on history | ? | ? | Author | Source site | Source site | Author | Inspiration only | Tested in-house | Yes, per recipe |
| Free to read | V | R | — R (paywall) | R | R (freemium) | R | R | V | R (app is paid) | Yes |

**Changes from Phase 1.** TasteAtlas moves from "No" to verified "Yes" on grouping variants, and in 2.1B from "no recipes" to recipes for about 7% of dishes, verified in a browser. Allrecipes, NYT Cooking, Samsung Food and BBC Good Food cells that Phase 1 rated from memory are now marked unverified unless a source confirmed them. "Partial" is replaced by evidence labels.

## Market gap analysis

The gap is narrower than Phase 1 stated but still real: knowing *that* variants exist is well served; comparing them *on shared attributes and cooking each one* is not.

| Gap | Evidence | Strength |
| --- | --- | --- |
| No attribute-level comparison of variants | TasteAtlas lists rank by rating only; Saveur and MasterClass describe styles in separate sections; no matrix or diff found | Strong (verified across sources) |
| Encyclopedia and cookbook are mostly split | TasteAtlas hosts sourced recipes for only about 7% of its dishes (none for biryani or the rice puddings tested); recipe sites carry one version with little context | Strong |
| Variant guides rarely attach a recipe to each style | Saveur links a recipe clearly only for Hyderabadi; MasterClass gives one recipe beside 11 styles | Moderate (two sources) |
| Indian ingredient naming is handled well only by Indian sites | Tarla Dalal glossary and Indian Healthy Recipes use dual names; RecipeTin mostly English | Moderate; global sites unverified |
| Origin claims are contested | Public complaints about TasteAtlas attribution | Moderate; reviews are anecdotal |
| Trust signals are inconsistent | BBC Good Food says recipes are tested in-house; Cookpad relies on Cooksnaps; RecipeTin credits inspiration only | Moderate |

**Gaps that are not real.** Cooking mode, servings scaling and ingredient checklists are standard on RecipeTin, BBC Good Food, Allrecipes and Samsung Food. Dishverse must match them, but they are not a differentiator. Ingredient-based search is well served by SuperCook and Samsung Food.

## UI/UX audit (2.1B)

Desktop screenshots were captured for all six priority platforms; mobile screenshots could not be captured. Mobile layout was instead measured at an emulated 390 × 844 phone viewport.

**How it was done.** Desktop: Chrome at a 1440 × 900 window. The page rendered at 1710 × 985 CSS pixels because of browser zoom, and screenshots were saved at 60% scale, so they show layout, not fine detail. Mobile: a second browser emulated a 390 × 844 Android phone, but its screenshots came back blank because the browser pane was hidden, so mobile findings come from measurements taken in the page (overflow, font size, position of the title, sticky elements, tap-target sizes). Nothing visual on mobile is claimed beyond these measurements.

| Platform | Desktop (screenshot) | Mobile at 390 × 844 (measured) |
| --- | --- | --- |
| TasteAtlas | Large photo carousel, serif display title, region chip with flag, tabbed sections; clean, no ads seen in the first screen | No horizontal scroll; 16 px body text; title starts 612 px down, below most of the first screen; 18 of 19 tappable items in the first screen are under 44 px |
| RecipeTin Eats | "Jump to Recipe / Video" buttons under the title; sidebar email signup; about 1,000 words before the recipe card; 30 of 57 images lack alt text | 18 px body; sticky header and a sticky footer ad; the recipe card starts about 11,000 px down (roughly 13 phone screens) |
| Serious Eats | "In This Article" table of contents beside the text; clear headings for broth, noodles, toppings, regions; 2 of 54 images lack alt text | 18 px body; title near the top; fixed header and a fixed adhesive ad banner; page is about 42,800 px long |
| Saveur | Full-bleed hero photo fills the first screen; the title only appears below it | 20 px serif body; title starts 379 px down; a full-screen overlay and a sticky footer unit were present on load |
| Cookpad | Left sidebar navigation; recipe cards show ingredient preview, time, servings and author; Premium filters and a persistent Premium banner | 16 px body; no horizontal scroll; register prompt at the top; 13 of 22 tappable items in the first screen under 44 px |
| BBC Good Food | A privacy consent dialog covers the page on load; strong filters (calories, servings, time, cuisine, diet, difficulty) | Consent dialog present; a fixed ad banner; 30 of 44 tappable items in the first screen under 44 px |

**Adopt**

- TasteAtlas's region chip with flag, and key-ingredient chips with alternatives ("chicken OR mutton"): compact and scannable.
- TasteAtlas's provenance note on each recipe, naming the authority behind it.
- Serious Eats's table of contents and attribute-based sections (broth, noodles, toppings): the closest editorial pattern to a comparison view.
- BBC Good Food's filter set (time, diet, difficulty) for browse pages.
- Cookpad's card pattern: ingredient preview, time and servings visible before opening a recipe.

**Improve**

- Put the recipe near the top. RecipeTin's card sits about 13 phone screens down; Dishverse's variant pages lead with the recipe and keep the story beside or below it.
- Turn TasteAtlas's static recipe text into an interactive card: scaling, unit switch, step timers, checklist.
- Show the title in the first screen on mobile; TasteAtlas and Saveur push it below a large photo.
- Make tap targets at least 44 px; every site measured has many smaller ones in the first screen.

**Avoid**

- Sticky ad banners and overlays on mobile (RecipeTin, Serious Eats, Saveur, BBC Good Food) on pages people cook from.
- Consent walls that block content before anything is shown.
- Images without alt text (RecipeTin: more than half).

**Desktop screenshots (14–15 December 2026).** Kept in the private working document, not in this public repository.

&#91;image: RecipeTin Eats biryani page: Jump to Recipe buttons and email sidebar\]

&#91;image: Serious Eats ramen guide: In This Article table of contents\]

&#91;image: Saveur biryani guide: full-bleed hero photo above the title\]

&#91;image: Cookpad empanadas search: recipe cards and Premium filters\]

&#91;image: BBC Good Food empanadas search: consent dialog over results\]

## Differentiation and taxonomy

**Final differentiation statement (2.1B).** Dishverse shows how one dish changes from region to region, compares the versions on the same attributes, explains why they differ with cited sources, and gives a reviewed recipe for each. TasteAtlas groups variants and hosts sourced recipes for some dishes; editorial guides (Saveur, Serious Eats, Japan's MAFF database) describe regional versions; recipe sites cook one version. None reviewed in Phase 2.1 or 2.1B compares variants on shared attributes with a reviewed recipe for each, so that combination, not variants or maps on their own, is Dishverse's claim.

*Diagram: A recipe belongs to one variant; a variant belongs to one dish (Dishverse taxonomy · 4 levels, biryani example)*

Dish family\
Dish\
Regional variant\
Recipe\
related dish, not a variant\
Pilaf family · spiced rice dishes\
Biryani · main dish, layered\
Pulao · usually an accompaniment\
Hyderabadi · kacchi method\
Kolkata · potato and egg\
Malabar · jeerakasala rice\
Kolkata biryani recipe · one sourced, reviewed method

Four levels, each a separate record. Variants of one dish can be compared directly. Distinct dishes in the same family (biryani and pulao) are linked as *related*, never merged as variants. Biryani versus pulao is the model: sources describe pulao as usually an accompaniment and biryani as a main dish, and note that the line between them is debated ([Wikipedia](https://www.wikiwand.com/en/articles/Biryani)).

| Level | Definition | Rule |
| --- | --- | --- |
| Dish family | A group of culturally distinct dishes that share a base idea | Browsing and "related dishes" only; never compared as variants |
| Dish | A named dish with its own identity and history (biryani, kheer, arroz con leche) | Has its own page; can belong to one family |
| Regional variant | A recognised regional or community version of one dish (Kolkata biryani) | Compared side by side with other variants of the same dish |
| Recipe | One concrete, sourced method for a variant | Carries a verification status; a variant can have several |

**Applied to the provisional catalogue:** Rice pudding becomes a *family* holding kheer, payasam, phirni, arroz con leche and others as separate *dishes*, not as variants of kheer. Kebab and noodle soup become families in the same way. Each dish inside them can then have its own regional variants.

## Amendments to the Phase 1 specification

All eight amendments are applied to the Phase 1 doc. Items 1 to 3 were factual corrections; items 4 to 8 were approved on 14 December 2026, with one refinement: distinct dishes keep their own identities, relationships between dishes are typed so new kinds can be added without redesign, and cross-dish comparison is not a v1 feature.

| # | Phase 1 says | Amendment | Status |
| --- | --- | --- | --- |
| 1 | TasteAtlas has "no variant comparison" | TasteAtlas groups and ranks regional varieties and links each to its own page; it lacks side-by-side attribute comparison and per-variant recipes | Applied |
| 2 | Feature matrix with Yes/No/Partial ratings | Replaced by the evidence-labelled matrix in this report; Phase 1 matrix marked superseded | Applied |
| 3 | "Variants are invisible. Every site treats biryani as one recipe" | Variants are visible as lists and editorial guides; what is missing is structured comparison with a recipe per variant | Applied |
| 4 | Comparison (R3) is the signature feature | Keep, and make "every compared variant has its own reviewed recipe" part of R3's done-when | Applied |
| 5 | Variant ordering not specified | Order variants by region or history, never by popularity ratings | Applied |
| 6 | Origin and history notes | Each origin claim needs a cited source; contested claims carry a "debated" label | Applied |
| 7 | Two-level model (dish, variant) | Four levels: dish family, dish, regional variant, recipe (see the taxonomy above) | Applied |
| 8 | Rice pudding, kebab, noodle soup in the catalogue | Treat these as families containing distinct dishes, not as dishes with variants | Applied |

## Limitations and their impact

The follow-up closed most first-pass gaps. What remains does not change the differentiation finding, but two items matter for later phases.

| Limitation | Impact on Dishverse |
| --- | --- |
| Mobile screenshots not captured (browser pane hidden); mobile findings are measurements only | Low for 2.1. Visual mobile review should be repeated in the design phase |
| Desktop screenshots are at 60% scale from a zoomed 1710 × 985 render, not a true 1440 × 900 viewport | Low; they show layout, not typography detail |
| Allrecipes, NYT Cooking, Samsung Food and SuperCook pages not reached | Medium: one of them could have a variant feature not seen. None is known for one |
| Allrecipes, Cookpad and BBC Good Food tested on one or two dishes only | Low; their search-first structure gives no sign of variant grouping |
| TasteAtlas recipe coverage (about 7%) is an estimate from two site counts (894 recipes, 12,418 traditional dishes) | Low; the exact share is not decision-relevant |
| Hindi-language search found no Hindi-first platform; app-only platforms were not searched | Medium for an India-first launch; worth one more pass in 2.3 |
| Japan's MAFF database licence not checked | Medium: if open, it is a strong sourced input for Japanese dishes (2.3) |
| Ads measured by page structure, not by viewing every ad | Low |

**Open questions carried forward**

| Carried forward | Goes to |
| --- | --- |
| Mobile visual verification with screenshots | UI/UX design phase |
| Licences for Japan's MAFF database and the Wikibooks Cookbook | Phase 2.3 |
| Spoonacular free-tier quota, pricing and attribution rule | Phase 2.3 |
| Allrecipes, NYT Cooking, Samsung Food and SuperCook features that could not be reached | Kept as unverified in the matrix; no further action planned |

## Sources

Pages opened in full (verified):

- [TasteAtlas: 10 biryani varieties ranked](https://www.tasteatlas.com/best-rated-biryani-varieties-in-the-world)
- [RecipeTin Eats: Biryani](https://www.recipetineats.com/biryani/)
- [Indian Healthy Recipes: Chicken Biryani](https://www.indianhealthyrecipes.com/chicken-biryani/)
- [Saveur: A Beginner's Guide to Biryani](https://www.saveur.com/south-asian-indian-biryani-guide)
- [TheMealDB API documentation](https://themealdb.com/documentation)
- [TasteAtlas: Empanadas](https://tasteatlas.com/empanadas) (metadata only; body did not load)

Pages seen through search results (reported):

- TasteAtlas variety and regional lists: [dumplings in China](https://www.tasteatlas.com/best-rated-dumplings-in-china), [empanada varieties](https://www.tasteatlas.com/best-rated-empanadas-varieties-in-the-world), [rice puddings](https://www.tasteatlas.com/best-rated-rice-puddings-in-the-world)
- [TasteAtlas on Wikipedia](https://en.wikipedia.org/wiki/TasteAtlas); [TasteAtlas reviews on Trustpilot](https://jp.trustpilot.com/review/www.tasteatlas.com)
- [Cookpad regions](https://blog.cookpad.com/uk/switch-to-any-cookpad-region); [Cookpad Bombay biryani](https://cookpad.com/us/recipes/10693994)
- [Samsung Food on the App Store](https://apps.apple.com/us/app/-/id1133637674); [Samsung Food launch announcement](https://news.samsung.com/ca/samsung-announces-global-launch-of-samsung-food-an-ai-powered-personalized-food-and-recipe-service)
- [SuperCook on the App Store](https://apps.apple.com/us/app/-/id1477747816)
- [Good Food app on the App Store](https://apps.apple.com/us/app/id533785308)
- [Allrecipes app guide](https://eathealthy365.com/a-users-guide-to-the-allrecipes-app/)
- [Tarla Dalal biryani collection](https://www.tarladalal.com/recipes-for-Biryanis-Veg-Biryani-Collection-222); [Tarla Dalal Hyderabadi veg biryani](https://www.tarladalal.com/biryani-veg-hyderabadi-biryani-2226r)
- [Hebbar's Kitchen Hyderabad recipes](https://hebbarskitchen.com/cuisines/hyderabad/)
- [Tasty Bombay biryani (mirror)](https://www.dashofchef.com/recipes/how-to-make-the-best-bombay-biryani-tasty-8246); [Serious Eats biryani (index)](https://www.eatyourbooks.com/library/recipes/1259384/lamb-or-chicken-biryani)
- Spoonacular free tier: [freeapihub](https://freeapihub.com/apis/spoonacular-api), [API directory](https://matrix-db-api-directory.pages.dev/api/spoonacular)
- Lesser-known: [MasterClass biryani styles](https://www.masterclass.com/articles/easy-chicken-biryani-recipe), [VinePair pizza map](https://vinepair.com/articles/regional-pizza-styles-us-map/), [Tasting Table world cuisines](https://tastingtable.com/category/world-cuisines/), [Gastro Obscura](https://www.atlasobscura.com/articles/about-gastro-obscura), [CountryReports recipes](https://countryreports.org/recipes), [Biryani on Wikipedia](https://www.wikiwand.com/en/articles/Biryani), [Empanada Atlas](https://artsandculture.google.com/story/wwWxyOeNKB4y7g)

Pages opened in a browser in 2.1B (verified, 14–15 December 2026):

- TasteAtlas: [Hyderabadi biryani](https://www.tasteatlas.com/hyderabadi-biryani), [Biryani](https://www.tasteatlas.com/biryani), [Empanadas](https://www.tasteatlas.com/empanadas), [Empanadas recipe](https://www.tasteatlas.com/empanadas/recipe), [Pizza Napoletana recipe](https://www.tasteatlas.com/pizza-napoletana/recipe), [Authentic recipes](https://www.tasteatlas.com/recipes), [Map](https://www.tasteatlas.com/map); recipe pages for ramen, tonkotsu ramen, jiaozi, xiaolongbao; dish pages for kheer, arroz con leche, rizogalo, empanadas chilenas
- [Serious Eats: Guide to Ramen Varieties](https://www.seriouseats.com/the-serious-eats-guide-to-ramen-styles)
- [Cookpad: empanadas search](https://cookpad.com/eng/rl/empanadas)
- [BBC Good Food: empanadas search](https://www.bbcgoodfood.com/search?q=empanadas)
- RecipeTin Eats and Saveur biryani pages (layout and mobile measurements)

Pages seen through search results in 2.1B (reported):

- TasteAtlas lists: [pizza varieties](https://www.tasteatlas.com/best-rated-pizza-varieties-in-the-world), [ramen varieties](https://www.tasteatlas.com/best-rated-ramen-varieties-in-the-world)
- [Serious Eats pizza roundup (syndicated)](https://www.aol.com/articles/12-homemade-pizza-recipes-better-190000819.html); [Great British Chefs pizza styles](https://www.greatbritishchefs.com/features/guide-to-pizza-styles); [Tasting Table ramen types](https://www.tastingtable.com/1165374/types-of-ramen-explained/); [Michelin ramen guide](https://guide.michelin.com/sg/features/know-your-ramen-10-types-and-where-they-come-from/news); [Wikibooks Cookbook: Empanada](https://en.wikibooks.org/wiki/Cookbook:Empanada); [SBS rice puddings](https://www.sbs.com.au/food/article/world-of-rice-pudding-recipes/aux4ogscn)
- RecipeTin: [beef empanadas](https://www.recipetineats.com/beef-empanadas/), [siu mai](https://www.recipetineats.com/siu-mai-shumai-steamed-dumplings/comment-page-4/)
- International: [MAFF Uchi no kyōdo ryōri](https://www.maff.go.jp/j/keikaku/syokubunka/k_ryouri/about/index.html), [MAFF 1,365-dish announcement](https://www.maff.go.jp/kyusyu/syokuryou/syokubunka/attach/pdf/mm_b.number-60.pdf), [Serai ramen map](https://serai.jp/gourmet/1209309), [nippon.com regional ramen](https://www.nippon.com/ja/japan-topics/c13806/), [Delish Kitchen regional recipes](https://delishkitchen.tv/curations/6766), [Meteored empanada route](https://www.meteored.com.ar/noticias/ocio/ruta-de-las-empanadas-guia-completa-recetas-segun-cada-provincia-argentina-turismo.html), [Diario Uno empanadas by province](https://www.diariouno.com.ar/sociedad/dia-internacional-la-empanada-como-se-preparan-acuerdo-cada-provincia-la-argentina-n1309809), [Billiken](https://billiken.lat/mi-pais/por-que-las-empanadas-argentinas-cambian-segun-la-provincia/), [Tarla Dalal biryani across India](https://tarladalal.com/recipes-for-main-rice-delicacies-biryanis-222)
