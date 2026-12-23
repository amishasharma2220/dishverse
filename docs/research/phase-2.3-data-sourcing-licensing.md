# Dishverse — Phase 2.3: Data Sourcing, Licensing and Feasibility Research

*A world of flavours. A universe of recipes.*

Dec 18, 2026 · Amisha

> Repository copy, exported 22 December 2026. Status: conditionally approved 18 December 2026; ten amendments applied.

Research only. Not legal advice.

> **Status: conditionally approved on 18 December 2026; amended the same day.** The hybrid acquisition strategy is approved. Ten amendments were applied throughout this report:
>
> 1. Launch estimates now separate dish families, dishes, regional variants and recipes: 30 dishes, about 60 to 100 recipes, with an optional first release of 10 dishes.
> 2. Per-release regional quotas are replaced by catalogue-wide coverage targets.
> 3. A commercially compatible production data policy applies from day one.
> 4. No NLP ingredient parser or nutrition engine is built in V1.
> 5. Cultural review is recorded separately from the four statuses.
> 6. Costs are split into editorial, kitchen testing, photography, engineering, infrastructure and maintenance, with the calculations shown.
> 7. Licensing questions for INDB, MAFF, the Korean portals and IFCT stay open; INDB was rechecked.
> 8. Sources now list URLs, licence versions, retrieval dates and evidence.
> 9. The master specification was updated to match.
> 10. Synthetic fixture data replaces restricted datasets for testing.

## Executive summary

**Recommendation: go to Phase 2.4, using a hybrid strategy.** No API or dataset gives Dishverse a legally publishable, culturally balanced recipe database. The database has to be built: open data supplies the structure, and Dishverse writes every recipe itself.

- **Recipe APIs are ruled out by their own terms.** Spoonacular lets you keep data for one hour and forbids building a database or a competing recipe site. Edamam’s web recipes carry no instructions and cannot be cached. TheMealDB’s free key cannot be used in a published app, and many of its recipes come from commercial sites.
- **Big recipe datasets are research-only.** RecipeNLG (2.2 million recipes) and Recipe1M+ were scraped from cooking websites and are limited to non-commercial research. They are not used in V1.
- **Open data is strong for structure, weak for recipes.** Wikidata (CC0) has the six test dishes in 44 to 118 languages, with variant links, but its facts need checking. It mixes regional biryani styles with chicken and egg versions, and gives no origin for biryani. FoodOn (CC BY 4.0) and USDA FoodData Central (CC0) cover ingredients and conversions.
- **Government sources help a few cuisines.** Japan’s MAFF documents 1,365 regional dishes, and Korea publishes open recipe APIs. Recipes credited to outside books and government photos still need permission.
- **Production data must be commercially usable from day one.** Non-commercial, research-only and unverified material never enters production, even in the portfolio stage.
- **Coverage is badly skewed.** TheMealDB has 60 British recipes and none for Nigeria, Ghana or Ethiopia, and no jollof rice or rice pudding. Dishverse uses catalogue-wide coverage targets, original research and honestly recorded cultural reviews.
- **The law sets the method.** Ingredient lists and plain steps are not protected in the US, but recipe prose, photos and, in the EU, databases are. Rewriting a copyrighted recipe is not a safe shortcut. Recipes are written from facts gathered across several sources, then tested.
- **Photos:** original photos for tested recipes, checked Wikimedia Commons photos for dish pages, and stock photos only for decoration. AI images are always labelled as illustrations and never shown as real dishes or as proof of testing.
- **V1 stays lean.** There is no NLP parser and no nutrition engine; editors enter structured ingredients, and tests run on synthetic fixtures.
- **Effort is mostly editorial.** Content effort, before engineering:
  - The biryani slice is about 52 hours.
  - 100 recipes is about 970 hours.
  - 1,000 recipes is about 8,700 hours, so growth beyond the launch needs contributors.
  - Engineering for V1 is a separate estimate of about 385 hours.

The four recipe verification statuses stay as approved, and the V1 scope is unchanged.

## Data source catalogue

Every source is classified with one of five labels:

- **Approved:** safe for the named use.
- **Conditional:** usable only if the stated conditions are met.
- **Restricted:** may be read for research only, under its own terms. Nothing from it enters production or test fixtures.
- **Unsuitable:** its terms or design conflict with Dishverse.
- **Unverified:** the licence or terms could not be confirmed.

A “Verified” note means the official page or the data itself was opened on 17 or 18 December 2026.

### Recipe APIs and recipe datasets

| Source | What it covers | Fields | Access | Licence and terms (verified) | Quality | Classification |
| --- | --- | --- | --- | --- | --- | --- |
| **TheMealDB** | Small community recipe database. 195 areas listed. Area filters returned British 60, Spanish 48, United States 34, Turkish 30, Chinese 27, Thai 27, Italian 21, India 15, and 0 for Nigeria, Ghana, Ethiopia, Korea, Peru, Lebanon and Indonesia (free key, 18 Dec) | Name, category, area, free-text instructions, up to 20 ingredient and measure pairs, image, YouTube link, source URL, tags | JSON API. Free test key “1” for development; a paid supporter key is needed to publish an app | Terms let users copy and modify API content but forbid scraping the site, reselling the API, and publishing apps on the free key. Most images are user-made; the CC flag was empty on every record tested. Many records cite commercial recipe sites as their source (Allrecipes, BBC Good Food, NYT Cooking, Daily Mail) | Inconsistent areas (“India” vs “Uruguayan”, some blank), ramen filed as Chinese, one biryani, no jollof or rice pudding | **Unsuitable:** not used for production, UI or pipeline testing. Dishverse tests with its own synthetic fixture data. TheMealDB cannot pass on rights in recipes and images it does not hold. |
| **Spoonacular** | Large API of web recipes, nutrition, ingredient parsing and meal planning | Rich structured JSON: ingredients with amounts, steps, nutrition, cuisines | Paid API, free tier of 50 points a day | Data may be cached for at most 1 hour. Only the recipe ID, title and image URL may be stored indefinitely. Building your own database, scraping, and creating a site “meant to provide the same experience” are all prohibited | Good structure, but recipes are third-party web content | **Unsuitable** as a data source. Its terms rule out the stored, curated database Dishverse needs. |
| **Edamam Recipe Search** | Index of 2 million+ web recipes, plus about 20,000 Edamam-owned recipes on the top plan | Title, image, ingredient lines, nutrition, link | Paid from $9 a month | Web recipes include no instructions, only a link to the original site. Caching is limited to URI, title, image and four macros, and only in a user’s password-protected account. Automated collection is forbidden. Attribution is mandatory | Good nutrition data | **Unsuitable.** Recipes link out, cannot be stored, and the owned set costs $399 a month. |
| **RecipeNLG** | 2,231,142 recipes, mostly English and North American | Title, ingredient strings, directions, source link, NER food entities | Download after agreeing to terms | Non-commercial research and educational use only. The researcher indemnifies the university against copyright claims. Recipes were scraped from cooking websites | Large, noisy, heavily US-weighted | **Restricted:** not used in V1, because no NLP parser is being built. Any future research use must meet its non-commercial research terms on its own; it never enters production. |
| **Recipe1M / Recipe1M+** | 1 million+ recipes and 13 million images scraped from cooking websites | Title, ingredients, instructions, image links | Registration on the im2recipe site | The paper is CC BY-NC-SA; the dataset’s own terms could not be read (site reachable only as a stored copy). The underlying recipes and photos belong to the original sites | Research benchmark | **Restricted:** same as RecipeNLG. Images must never be used. |
| **RecipeDB (IIIT-Delhi)** | 118,171 recipes from 22+ world regions, strong on Indian cuisine | Ingredients with form and state, region, nutrition, flavour links | Web interface | No reuse licence found. Built from recipe websites | Useful research reference | **Restricted:** reference only. Licence unverified. |

### Open knowledge sources

| Source | What it covers | Licence (verified) | Classification |
| --- | --- | --- | --- |
| **Wikidata** | Dish, ingredient, cuisine and place items with IDs, multilingual labels, origin countries, ingredient links, images and links to Wikipedia in many languages | Structured data is CC0 (public domain dedication) | **Approved** for identifiers, multilingual names, aliases, relationships and links. Every fact still needs editorial checking (see sample testing). |
| **Wikipedia** | Encyclopaedic articles on dishes, history and regional variants in many languages | Text is CC BY-SA 4.0 (older edits 3.0) and GFDL | **Approved** as a research reference for facts. **Conditional** for any copied or adapted text: it needs attribution and share-alike on that text. Plan to write original prose instead. |
| **Wikibooks Cookbook** | 3,836 pages in Category:Recipes. Pages exist for biryani, jollof rice and rice pudding; pizza and ramen are only disambiguation pages | CC BY-SA 4.0 | **Conditional:** a recipe adapted from it must carry attribution and stay CC BY-SA. Quality is low (see sample testing), so use it as a lead, not a source of truth. |
| **Wikimedia Commons** | Millions of photos, including many dish photos from their home regions | Per file: public domain, CC0, CC BY or CC BY-SA. Structured data is CC0 | **Conditional:** approved per image after checking the licence, author, identity of the dish and any people shown. |
| **FoodOn** | Food ontology with about 39,500 classes: ingredients, food sources, processes and product types | CC BY 4.0 | **Approved** for canonical ingredient IDs and hierarchy, with attribution. |

### Government, nutrition and academic sources

| Source | What it covers | Access | Licence (verified) | Classification |
| --- | --- | --- | --- | --- |
| **Japan MAFF “Uchi no Kyodo Ryori”** | 1,365 regional Japanese dishes with origins, history and recipes, searchable by all 47 prefectures. Partial English site | Web pages and PDFs; no API | MAFF content uses the Public Data License 1.0. Attribution and a “modified” note are required, and the result must not look government-made. Photos and third-party material need prior permission. Many recipes credit a published local cookbook as the provider, so those recipes are not MAFF’s to license | **Conditional:** MAFF-authored history and descriptions with attribution. Recipes credited to outside books, and all photos, need permission. Japanese only. |
| **Korea: MFDS recipe DB (data.go.kr 15060073)** | Korean recipes with ingredients, steps, images and per-serving nutrition | Free open API, JSON and XML | Listed as “no restriction on scope of use”. Photo rights and exact attribution wording not confirmed | **Conditional:** promising for Korean dishes. Confirm the portal’s terms and photo rights before use. |
| **Korea tourism multilingual food API (data.go.kr 15174840)** | Korean dish names, descriptions and images in several languages | Open API | Listed as “no restriction on scope of use” | **Conditional:** useful for multilingual names. Same checks as above. |
| **USDA FoodData Central** | US nutrient data for foundation foods, SR Legacy, FNDDS and branded foods, including portion weights | Free API key; 1,000 requests an hour; bulk downloads | CC0. Citing FDC as the source is requested | **Approved** for nutrition and volume-to-weight conversions. Weak for South Asian, African and East Asian ingredients. |
| **Indian Food Composition Tables 2017 (ICMR-NIN)** | 528 key Indian foods, 151 components, raw foods only | PDF book; Nutrify India app | Copyright NIN 2017, all rights reserved, no warranty | **Restricted:** cite single values as references. Ask NIN for permission before loading the tables in bulk. |
| **Indian Nutrient Databank (INDB)** | 1,095 foods and 1,014 commonly eaten Indian recipes with ingredient amounts and serving sizes | GitHub and an Excel download | The paper is CC BY 4.0, but the data repository shows no licence, and the article’s data statement grants none. With no licence, no reuse right is granted | **Unverified:** blocked from production. Ask the authors for a licence. Original biryani research does not depend on it. |
| **FAO/INFOODS West Africa composition table 2019** | Nutrient data for West African foods and some recipes | Free Excel and PDF | CC BY-NC-SA 3.0 IGO | **Restricted:** research reference only. Its non-commercial licence keeps it out of production under the data policy, unless FAO grants permission. |
| **Open Food Facts** | Packaged products worldwide: barcodes, ingredients, nutrition | Free API and dumps | Database ODbL, contents DbCL, images CC BY-SA 3.0. Attribution and share-alike apply | **Conditional, low priority:** not a recipe source. Possibly useful later for branded pantry items. |
| **Public-domain cookbooks** (e.g. Project Gutenberg) | Historical recipes, mostly British and American before 1929 | Free texts | Public domain in the US when published before 1929; status differs in other countries | **Conditional:** approved for historical context and adaptations, after checking public-domain status for each title. Heavily Western. |
| **Other government archives** | National culinary heritage pages, UNESCO intangible heritage files, tourism boards | Varies | Usually all rights reserved | **Unverified:** case by case. Use them as factual references and cite them; do not copy text. |

## Licensing and permissions matrix

“Yes” means the terms allow it. “No” means the terms forbid it. “Unclear” means the terms do not say, or the right belongs to someone else. Commercial use matters even for a portfolio: Dishverse should be built so that it could launch commercially without a data rebuild.

| Source | Store in our database | Publish on Dishverse | Commercial use | Redistribute or export | Attribution | Share-alike |
| --- | --- | --- | --- | --- | --- | --- |
| Wikidata | Yes | Yes | Yes | Yes | Not required (a credit is good practice) | No |
| Wikipedia text | Yes | Yes, with conditions | Yes | Yes | Required | Yes, for copied or adapted text |
| Wikibooks Cookbook | Yes | Yes, with conditions | Yes | Yes | Required | Yes, for the adapted recipe |
| Wikimedia Commons | Yes | Yes, per file | Depends on the file (most yes) | Yes | Required unless PD or CC0 | Only for CC BY-SA files that are edited |
| FoodOn | Yes | Yes | Yes | Yes | Required | No |
| USDA FoodData Central | Yes | Yes | Yes | Yes | Requested | No |
| MAFF (MAFF-authored text) | Yes | Yes, with conditions | Unclear (PDL 1.0 not explicit on the page read) | Yes | Required, with URL, date and a “modified” note | No |
| MAFF (third-party recipes, photos) | No, without permission | No, without permission | No | No | n/a | n/a |
| Korea data.go.kr datasets | Likely yes | Likely yes | Listed as unrestricted; confirm | Likely yes | Confirm | Unclear |
| IFCT 2017 | Single values as cited facts | Single values with citation | Unclear | No, for bulk tables | Required | n/a |
| INDB | Unverified | Unverified | Unverified | Unverified | Unverified | Unverified |
| FAO/INFOODS WAFCT | Yes | Yes | **No** (NC licence) | Yes, non-commercial | Required | Yes |
| Open Food Facts | Yes | Yes | Yes | Yes | Required | Yes, for a derived database |
| Public-domain cookbooks | Yes | Yes | Yes | Yes | Not required (cite as history) | No |
| TheMealDB | Copying allowed by its terms | Free key: no app publication | Paid key only | No reselling | Required on paid key | n/a |
| TheMealDB recipe content | **Unclear:** many records point to commercial sites, which own the original text and photos | No | No | No | n/a | n/a |
| Spoonacular | Only ID, title and image URL; other data for 1 hour at most | Live display only | Yes, but not for a competing recipe site | No | Required (source name and link) | n/a |
| Edamam | Only URI, title, image, 4 macros | Link-outs only | Paid plans | No | Required, with Edamam badge | n/a |
| RecipeNLG, Recipe1M+, RecipeDB | Internal research copy only | **No** | **No** | **No** | Required citation | n/a |
| Unsplash photos | Yes | Yes | Yes | Not as a collection that copies Unsplash | Not required | No |
| Pexels photos | Yes | Yes | Yes | Not on other stock or wallpaper sites | Not required | No |

**Production data policy (amendment 3).** Only material that is licensed for commercial use, or is Dishverse’s own work, can enter the production publishing pipeline. This applies from the first release, even while Dishverse is a portfolio project, so a commercial launch never needs a data rebuild. Non-commercial (NC), research-only, unverified and Unsuitable material never enters production. Every stored item carries its source, licence and version, attribution text, retrieval date and allowed uses, and the publishing step refuses anything that fails the policy. Using a source for research, such as reading it for facts, must comply with that source’s own terms on its own; it does not make the source usable in production.

## API pricing and limitations

Prices are from the providers’ own pages, checked 17 to 18 December 2026. Nothing was purchased and no account was created, so live responses from the paid APIs were not tested.

| API | Free tier | Paid plans | Limits that matter for Dishverse |
| --- | --- | --- | --- |
| TheMealDB | Test key “1” for development and education | Supporter key through PayPal; the page states no price | Free key cannot publish an app. Some features are premium-only (multi-ingredient filter, latest meals, full listings beyond 100 items). No stated rate limit |
| Spoonacular | 50 points a day, 1 request a second, 2 concurrent; stops at the limit | Cook $29/month (1,500 points a day), Culinarian $79 (4,500), Chef $149 (10,000), Enterprise from $300 | A call costs about 1 point plus 0.01 per result. Data may be cached for 1 hour at most; must be deleted if access stops. No own database, no competing recipe site |
| Edamam Recipe Search | 10-day trial on some plans | Basic $9/month (10,000 calls, 10 a minute), Core $99 (500,000 calls), Plus $399 (1 million calls, Edamam-owned recipes with instructions), Unlimited by quote | Web recipes have no instructions. Caching only in signed-in user accounts. Attribution badge required. Only human, user-driven requests |
| USDA FoodData Central | Free; data.gov key; 1,000 requests an hour per IP (DEMO\_KEY: 30 an hour, 50 a day) | None | Bulk downloads make the API optional |
| Wikidata Query Service | Free | None | Heavy combined queries timed out during testing and had to be split into smaller ones. Bulk dumps are available for large imports |
| Korea data.go.kr | Free | None | Needs a portal API key. Daily call limits are not shown on the dataset page |
| Open Food Facts | Free | None | Rate limits not stated on the terms page; bulk dumps available |

**What an API-first Dishverse would cost per month:** Spoonacular Cook at $29 (about ₹2,500) is the cheapest plan with enough calls. Its terms would still stop Dishverse from keeping the recipes, editing them, building variant comparisons or the map. So the money buys a thinner product, not a faster one.

## Copyright and licensing analysis

This is a summary of how the law generally works, written to set safe rules for Dishverse. It is not legal advice. India and the United States are covered because Dishverse is built in India and most recipe sources are American; the EU is covered because its database right is the strictest.

### What is and is not protected

| Element | Position | Practical rule |
| --- | --- | --- |
| **Ingredient list and quantities** | The US Copyright Office says a plain list of ingredients is not copyrightable, and it will not register a recipe that is only a set of ingredients and a process ([Circular 33](https://www.copyright.gov/circs/circ33.pdf)). | Facts can be used. Copying one site’s exact list still copies its selection, so record ingredient data from several sources or from our own testing. |
| **Simple instructions** | Not protected in the US when they are a bare series of steps. | The facts of a method (“fry the onions until golden”) are free. |
| **Descriptive or creative writing** | Protected wherever the text explains or depicts the process with creative expression, including headnotes, stories, tips and the specific wording of steps. | Never copy or closely paraphrase recipe prose. Write every method from scratch. |
| **Culinary history and facts** | Facts are not protected. The way a historian or writer expressed them is. | Extract facts, cite the source, write new sentences. |
| **Photographs** | Fully protected. A photo of a dish is the photographer’s work. | Only use photos with a clear licence or our own. |
| **Databases and compilations: India** | India has no separate database right. A compilation is protected only if its selection or arrangement shows skill and judgement with a minimal degree of creativity (Supreme Court, *Eastern Book Company v. D.B. Modak*, 2007). | Copying the structure or selection of someone’s collection can still infringe. |
| **Databases: EU and UK** | A separate 15-year right protects databases that needed substantial investment. Extracting or reusing a substantial part is forbidden, and so is repeatedly taking small parts ([Directive 96/9/EC](https://eur-lex.europa.eu/eli/dir/1996/9/oj/eng)). | Do not bulk-copy European recipe sites or databases, even if each recipe is unprotected. |
| **Terms of service** | A site’s terms are a contract with the user. TheMealDB forbids scraping its website; Spoonacular forbids scraping its API and building a database; Edamam forbids automated collection. | Treat “publicly accessible” as “readable”, not “reusable”. Obey robots.txt and the terms. |

### Why rewriting a copyrighted recipe is not automatically safe

- A close paraphrase keeps the original’s structure, order and choices, and can still infringe.
- Systematic rewriting of many recipes from one site can take a substantial part of its database (EU) or its selection (India).
- It usually breaks the site’s terms if the copying was automated.
- It is also an editorial problem: a recipe rewritten without testing carries over the original’s mistakes under Dishverse’s name.

**Safe method:** read several independent sources, extract only facts (ingredients, ratios, technique names, regional context), check them against each other, then write an original recipe and test it. Record every source consulted.

### AI-assisted writing

- The US Copyright Office’s January 2025 report says purely AI-generated material is not protected, and prompts alone do not make someone the author. Human creative control over the final text is what counts ([USCO, Part 2](https://www.copyright.gov/newsnet/2025/1060.html)).
- **Rules for Dishverse:**
  - AI may help with structure, unit conversion, translation drafts and checking for inconsistencies.
  - A human writes or substantially rewrites every published sentence, and checks every fact against a cited source.
  - AI is never used to “rewrite” a copyrighted recipe. That is still copying, and the AI may reproduce the original’s wording.
  - Record AI use in the editorial log for each recipe.

### Creative Commons licences

| Licence | Use on Dishverse |
| --- | --- |
| CC0 / public domain | Free to use. Credit anyway as good practice. |
| CC BY | Use with attribution: author, title, licence and link. |
| CC BY-SA | Use with attribution. Anything adapted from it must be shared under the same licence. Keep CC BY-SA material in clearly marked blocks (for example, one photo or one adapted recipe) so it does not spread to the whole site. |
| Any NC licence | Never in production, even while Dishverse is a portfolio project. Research reference only, under the licence’s own terms. |
| ND licences | Use unchanged only. Avoid. |

## Practical sample-data assessment

Real records were pulled on 18 December 2026 from the three sources that allow it without an account: TheMealDB (free test key), the Wikidata Query Service, and the Wikibooks API. Spoonacular and Edamam were not tested because that needs an account. RecipeNLG, Recipe1M+ and RecipeDB were not downloaded, because their terms limit use to research and would not change the conclusion. MAFF was read from its published pages.

### Coverage of the six test dishes

| Dish | TheMealDB (name search) | Wikidata item | Wikidata subclasses (variants) | Wikidata origin | Wikibooks Cookbook |
| --- | --- | --- | --- | --- | --- |
| Biryani | 1 record: Lamb Biryani (52805), area “India” | Q271555, labels in 92 languages | 22 | **None recorded** | Yes, “Cookbook:Biryani” |
| Pizza | 3 records: Cassava pizza (Venezuela), Matambre a la Pizza (Argentina), Pizza Express Margherita (Italian) | Q177, 118 languages | 159 | Italy | Disambiguation page only |
| Ramen | 1 record: Ramen Noodles with Boiled Egg, area “Chinese” | Q234646, 90 languages | 58 | “People’s Republic of China” | Disambiguation page only |
| Empanadas | 6 records across Argentina, Uruguay, Portugal and two with a blank area | Q747457, 50 languages | 8 | None recorded | Near-empty stub (31 bytes, last edited 2010) |
| Rice pudding | **0** (“pudding” returns 11, nearly all British) | Q19029, 61 languages | 8 | None recorded | Yes, “Cookbook:Rice Pudding” |
| Jollof rice | **0** | Q816663, 44 languages | **0** | Ghana / Senegal / Nigeria | Yes, but tagged “Incomplete recipes” |

### Sample record: TheMealDB, Lamb Biryani (ID 52805)

Instructions are 2,186 characters of free text. Ingredient and measure pairs exactly as returned:

> *Verbatim ingredient list omitted from the public repository: TheMealDB data and the blog text it adapts are not licensed for redistribution here. The record has about 20 ingredient and measure pairs; the problems found are listed below.*

Source field: relishthebite.com (a commercial recipe blog). CC flag, image source and modified date: all empty.

**Problems found:**

- The 20-slot limit is reached exactly, so the record may be truncated.
- Cumin appears twice as two separate lines (“Cumin seeds” and “Cumin Seeds”).
- Preparation and quantity are mixed into the measure field (“3 sliced thinly”, “½ tsp dissolved in ½ cup warm milk”).
- Qualitative amounts: “Leaves” for mint and coriander.
- A regional name with no canonical link: “Khus khus” is poppy seed.
- Imperial and US cups mixed with tablespoons; no gram weights.
- No servings, prep time or cook time fields at all.
- No regional variant: “Lamb Biryani” does not say whether it is Hyderabadi, Lucknowi or another style.
- The instructions appear adapted from the cited blog, so their copyright status is unclear.

### Sample record: Wikibooks, Cookbook:Biryani

The opening lines of the ingredient list as published:

> *Verbatim excerpt omitted from the public repository (Wikibooks text is CC BY-SA and is cited, not copied). The list opens with a whole chicken, lentils, rice and whole spices; the problems found are listed below.*

The page sits in the categories “Recipes without servings” and “Recipes without cooking time”.

**Problems found:**

- **Factual error:** masoor is red lentil, not “whole black lentils”.
- Typo: “springs” for sprigs.
- Lentils in a biryani suggest a specific regional style, but no region is named.
- Mixed units: “1 ea. (1.5 kg)”, cups and tablespoons.
- No servings or times.

### Sample record: Wikidata, biryani subclasses

The 22 items listed as subclasses of biryani (Q271555):

> Ambur \[India\] · potato · Kalyani \[India\] · Sindhi \[Pakistan\] · Kolkata \[British Raj\] · Hyderabadi · Kappa · Thalassery · mutton · chicken · fish · beef · egg · Malabar · Dindigul · Delhi · Memoni · Bhatkali · Beary · Dhakai · Trivandrum Travancore · “Varieties of biryani”

**Problems found:**

- Regional variants (Ambur, Hyderabadi, Dhakai) and protein versions (chicken, mutton, egg) sit in the same flat list, so Wikidata does not separate a variant from a recipe choice. This is exactly the distinction the approved Dishverse taxonomy makes.
- A list article, “Varieties of biryani”, is wrongly modelled as a kind of biryani.
- Origin is missing for most entries, and Kolkata biryani is given the historical British Raj rather than India.
- Lucknowi (Awadhi) biryani is not in the list, although it is one of the best-known styles.
- For ramen, “People’s Republic of China” as country of origin is anachronistic: the state was founded in 1949, after ramen was established in Japan.

### Sample record: MAFF regional recipe format

MAFF recipe pages and PDFs give servings ("材料（4人分）", ingredients for 4), metric weights ("薄力粉 300g", soft flour 300 g), some quantity ranges ("塩 2～3g", salt 2 to 3 g), the main region where the dish is passed down, and the recipe provider. One Niigata entry credits a book published by a commercial publisher as the provider. MAFF’s own copyright page sends anyone wishing to use photos or third-party material to the responsible division first.

### What the tests show

| Check | TheMealDB | Wikidata | Wikibooks | MAFF |
| --- | --- | --- | --- | --- |
| Ingredient completeness | Capped at 20; duplicates | Partial ingredient links only (e.g. biryani: rice, meat, fish, egg) | Mostly complete, with errors | Complete |
| Measurement units | Mixed; no weights | n/a | Mixed | Metric, consistent |
| Cooking times | Missing | n/a | Often missing | Sometimes |
| Servings | Missing | n/a | Often missing | Yes |
| Regional information | One loose “area” string | Origin country, often missing or wrong | Category only | Prefecture and area |
| Provenance | Source URL to third-party sites | Item history | Page history | Named provider |
| Duplicates | Duplicate ingredient lines | Variant lists mix kinds | n/a | n/a |
| Variant identification | None | Partial, mixed with protein options | None | Regional by design |

**Conclusion:** no tested source is publishable as-is. Wikidata is the best skeleton for dish identity, names and relationships. Every recipe needs to be researched and written by Dishverse.

## Global cuisine coverage analysis

The ratings below are judgements from the sources checked in this phase, not a full census. “Open data” means data Dishverse can legally reuse.

| Region | Openly reusable recipe data | Reference and fact sources | Rating | Main gap |
| --- | --- | --- | --- | --- |
| South Asia | Little. INDB (licence unverified); Wikibooks has a few pages of mixed quality | Wikipedia and Wikidata are strong on dish identity; IFCT for nutrition (restricted); RecipeDB as a reference | Medium | Regional variants are well documented online but almost all in copyrighted blogs and books |
| East Asia | Strong for Japan (MAFF, 1,365 regional dishes) and Korea (open government APIs) | Wikidata strong; Chinese regional cuisine weaker in open English data | Medium to strong | Chinese regional cuisines; translation from Japanese and Korean |
| Southeast Asia | Little | Wikidata and Wikipedia | Weak to medium | No government recipe datasets were found in this phase |
| Middle East | Little | Wikidata, Wikipedia; TheMealDB returned 0 for Lebanese | Weak | Levantine, Persian and Gulf dishes need original research |
| Europe | Wikibooks, public-domain cookbooks (British and American), many Commons photos | Strong | Strong | Risk of over-representation |
| Africa | Almost none. TheMealDB returned 0 for Nigeria, Ghana and Ethiopia. FAO/INFOODS covers ingredients only (non-commercial) | Wikidata entries thin: jollof rice has 0 subclasses and 44 language labels, against 118 for pizza | Very weak | Recipes, variants and photos all need original work and community reviewers |
| North America | Plentiful, but mostly copyrighted; public-domain historical cookbooks | Strong | Strong | Over-representation in every large dataset tested |
| Latin America | Little open data | Wikidata medium; TheMealDB has some Argentine and Uruguayan records with third-party sources | Weak to medium | Andean, Central American and Caribbean regional cuisines |
| Oceania | Very little | Wikidata; FAO Pacific Islands composition tables for ingredients | Weak | Indigenous and Pacific Island food knowledge needs community consent and care |

### Strategy so Dishverse does not become another Western catalogue

1. **Catalogue-wide coverage targets instead of per-release quotas (amendment 2).** Individual releases may lean towards one region, but the published catalogue as a whole must meet these targets:
   - **When the 30-dish V1 collection is complete:** no macro-region above 40% of dishes; Europe and North America together at most 20%; Africa at least 10%; every macro-region except Oceania with at least 2 dishes; Oceania planned for the first expansion with community partners.
   - **After V1:** move towards no macro-region above 25%.

   The targets are checked automatically and shown on a public coverage page. The India-first audience is served by South Asia being the largest single region, not by a fixed 15 Indian and 15 international split. Phase 2.4 sets the actual collection.
2. **Pick dishes by cultural significance, not by data availability.** If a culturally important dish has thin open data, that is a reason to research it, not to skip it.
3. **Use local-language and official sources first:** government culinary programmes (MAFF, Korea’s portals), national heritage files, university food-science work, and cookbooks written by people from the cuisine.
4. **Name dishes in their own language first,** with the native script, transliteration and an English description. Avoid words like “exotic” or “ethnic”.
5. **Give every variant a named region and community,** never just a country, and record contested origins as contested (for example jollof rice in Ghana, Nigeria and Senegal).
6. **Seek a cultural review for each cuisine and record it honestly** (see the workflow below).
7. **Report coverage publicly:** a coverage page showing dishes per region keeps the bias visible.

## Ingredient normalization feasibility

Each recipe ingredient line should be stored as structured parts, each linked to a canonical ingredient. Example from the TheMealDB biryani record:

| Raw line | Canonical ingredient | Form | Preparation | Quantity | Unit | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| Khus khus \| ½ tbsp | poppy seed (alias: khus khus, khaskhas) | whole seed | none | 0.5 | tbsp | regional alias |
| Onions \| 3 sliced thinly | onion | whole | sliced thinly | 3 | piece | count, not weight |
| Saffron \| ½ tsp dissolved in ½ cup warm milk | saffron + milk | threads; liquid | steeped | 0.5 + 0.5 | tsp + cup | two ingredients in one line |
| Mint \| Leaves | mint | fresh leaves | none | unspecified | qualitative | needs an editorial amount |
| Garlic \| 4 whole | garlic | clove? bulb? | none | 4 | ambiguous | needs editorial decision |

### What can be automated, and how reliably

| Task | Approach | Reliability | Editorial review |
| --- | --- | --- | --- |
| Split lines into quantity, unit, ingredient and preparation | Not built in V1: editors enter each line already split into fields. A simple rule-based import helper can be added later | High for common English lines; lower for mixed lines | Spot-check every recipe |
| Fractions, ranges (“2 to 3 g”), unicode fractions | Rules | High | No |
| Unit conversion (tsp, tbsp, cup, oz, lb to metric) | Fixed conversion table | High | No |
| Volume to weight (1 cup basmati rice to grams) | Ingredient-specific densities from USDA FoodData Central portion weights | Medium; varies by ingredient and form | Yes, for key ingredients |
| Canonical matching (“cilantro” = “coriander leaves”) | Dictionary seeded from Wikidata labels and aliases, FoodOn classes and our own alias table | Medium for common items; low for regional names | Yes, for every new alias |
| Multilingual aliases (jeera, elaichi, 薄力粉) | Wikidata labels in many languages plus an editor-maintained alias table | Medium | Yes |
| Ingredient forms (whole, ground, paste, fresh, dried) | Controlled list of forms per ingredient | Medium | Yes |
| Qualitative amounts (“to taste”, “a pinch”, “leaves”) | Store as qualitative with an optional editorial guide amount | Detection is high; the amount needs a person | Yes |
| Optional ingredients and alternatives | Flags and alternative groups, entered by editors | Low to automate | Yes |
| Ingredient groups (“for the marinade”, “for the rice layer”) | Headings in our own recipe format | High when we write the recipe | No |
| Ambiguous counts (“4 garlic”, “1 piece cinnamon”) | Detected automatically, resolved by a person | Low | Yes |

**Conclusion (amended).** V1 does not build an NLP ingredient parser or a nutrition engine (amendment 4). Because Dishverse writes its own recipes, editors enter every ingredient line in structured form, choosing the canonical ingredient, form, preparation, quantity and unit from controlled lists, and validation rules catch errors. V1 needs only three small, curated pieces:

- **An ingredient table with aliases and forms:** about 250 to 400 items for the launch dishes.
- **A fixed unit conversion table.**
- **A density table** for the ingredients that need volume-to-weight conversion under R12, with values from USDA FoodData Central.

Nutrition is out of V1 scope, as the master spec already says. The model keeps room for a parser and nutrition calculations later, since quantities are stored in standard units and every ingredient links to FoodOn and USDA identifiers where they exist.

**Testing data (amendment 10):** UI and pipeline tests use original synthetic fixtures written for Dishverse: invented dishes such as “Test Pilaf A”, recipes and ingredients that cover the edge cases above. They are clearly marked as fixtures and never use records from restricted datasets.

## Photography and media strategy

| Source | Licence (verified) | Attribution | Cultural accuracy | Visual consistency | Cost | Use |
| --- | --- | --- | --- | --- | --- | --- |
| **Original photography** | Owned by Dishverse | Credit the photographer | Highest: it is the tested recipe | Fully controlled | Ingredients plus time; a phone with natural light is enough for V1 | **Primary** for every Kitchen tested recipe |
| **Wikimedia Commons** | Per file: PD, CC0, CC BY or CC BY-SA | Required unless PD or CC0 | Often good: many photos are taken in the dish’s home region. Captions can still be wrong | Uneven | Free | **Documentary images** for dish and variant pages, after checking each file |
| **Unsplash** | Free, commercial use allowed. No compiling images to replicate a similar or competing service | Not required; credit given anyway | Often poor: images are tagged loosely, styled for Western food media, and the dish is often misidentified | Good | Free | **Decorative only** (region headers, mood). Never as “this dish” |
| **Pexels** | Free, commercial use allowed. No reselling unaltered copies, no implying endorsement, no use as a trademark | Not required; credit given anyway | Same weakness as Unsplash | Good | Free | **Decorative only** |
| **Government archives** (e.g. MAFF) | Usually separate permission for photos | Required | High | Uneven | Free, if permission is given | **By permission only** |
| **AI-generated images** | No copyright protection in the US for purely AI output; tool terms vary | Must be labelled | Unreliable: models invent plating, garnish and ingredients, and default to Western styling | High | Low | **Illustrations only**, clearly labelled |

### Rules

1. Every image record stores its type: `original_photo`, `documentary_photo`, `stock_photo` or `ai_illustration`. It also stores source, author, licence, attribution text and the dish it shows.
2. A recipe card shows only an original photo of that recipe, or no photo. A recipe is never illustrated with another cook’s dish.
3. **AI-generated images are never shown as documentary photographs or as evidence of a Kitchen tested recipe.** Every AI image carries a visible “AI illustration” label and alt text that says so, and the code refuses to attach one to a recipe’s tested status.
4. Stock photos never appear on a dish or variant page as “this dish”, because the identity of the dish cannot be verified.
5. Before a Commons photo is used, a reviewer confirms the dish and region, checks that the licence matches the file history, and checks for identifiable people.
6. Use one house style for original photos: natural light, a plain backdrop and the dish served the way it is served in its home region.

**Cost estimate for original photography:** about ₹0 to ₹300 per recipe beyond the ingredients already bought for kitchen testing, plus about 30 minutes to shoot and edit. Photos come out of testing, so testing and photography should happen in the same session.

## Editorial verification workflow

The four approved statuses stay as they are: **Draft, Source verified, Editorial reviewed, Kitchen tested.** The workflow below sets what must be true before a recipe can move up. Each gate is a checklist stored with the recipe, with the name and date of whoever passed it.

| Stage | What happens | Output | Status reached |
| --- | --- | --- | --- |
| 1. Source discovery | Find at least three independent credible sources for the dish or variant, at least one from inside the cuisine where one exists (a local-language book, government source, or cook from that community). Never fewer than two; when only two exist, record why. Log every source with URL or citation and date | Source log | Draft |
| 2. Licensing check | Classify each source using this report’s labels. Restricted and Unsuitable sources may be read for orientation but nothing is copied from them | Licence notes per source | Draft |
| 3. Fact extraction | Record facts only: ingredients, ratios, technique, region, occasion, history, with a citation for each. No prose is copied | Fact sheet | Draft |
| 4. Original recipe development | Write the recipe in the Dishverse structure: canonical ingredients, metric and US units, servings, times, ingredient groups, steps. Note any AI help in the log | Recipe draft | Draft |
| 5. Source verification | A second check that every fact has a citation, quantities agree with the sources within reason, and differences between sources are explained | Verification checklist | **Source verified** |
| 6. Cultural verification | If a reviewer who knows the cuisine is available, they check the name, region, variant identity, ingredients and how the dish is described. Their name, relationship to the cuisine and date are recorded, and disagreements are kept, not hidden. If no review happened, the record says so | Reviewer notes | Recorded separately; not one of the four statuses |
| 7. Editorial review | An editor checks clarity, units, allergens, food-safety steps (temperatures, raw meat handling), consistency with the house style, and that no sentence is copied. A plagiarism check runs on all prose | Review checklist | **Editorial reviewed** |
| 8. Kitchen testing | Cook the recipe as written. Record actual times, yield, problems and changes, and take the original photos | Test log and photos | **Kitchen tested** |
| 9. Publishing | Publish with status badge, sources, attribution for any licensed material, and last-reviewed date | Live page | (status unchanged) |
| 10. Corrections | Readers and reviewers can report errors. Each fix is logged with date and reason. A factual or safety fix demotes the recipe to its last valid status until re-checked | Public change log | May go down a level |

**Rules:**

- The status shown to users is always the lowest gate actually passed. It is never set by hand.
- “Kitchen tested” applies to one recipe version. Updated 22 December 2026 under the Phase 2.4 rules: any material change to ingredients, quantities, servings, temperatures, times or instructions creates a new version, which starts at Draft and must be verified, reviewed and tested afresh. It inherits no status from the earlier version.
- **Cultural review is recorded separately from the four statuses (amendment 5).** It has three values: not reviewed, reviewed by a community member, or reviewed by a subject expert. Each review names the reviewer, their relationship to the cuisine and the date, and needs their consent to be credited.
- **Never claim independence that did not happen.** If the author also did the editorial review, the record says “self-reviewed”, and the site never describes the recipe as independently verified. The author’s own background in a cuisine does not count as a cultural review of their own work.

## Acquisition strategies and cost estimates

### The three options

|  | A. API-first | B. Open data + original research | C. Hybrid |
| --- | --- | --- | --- |
| How it works | Pull recipes live from Spoonacular or Edamam | Research and write every dish, variant and recipe by hand, using open sources as references | Open data (Wikidata, FoodOn, USDA, Commons) supplies dish identity, names, relationships, ingredient master data, nutrition and documentary images. Recipes and descriptions are original editorial work |
| Legal fit | **Fails.** Data cannot be stored beyond an hour, no own database, no competing recipe site, Edamam gives no instructions | Strong | Strong |
| Fit with the approved V1 scope | **Fails.** Variant comparison, the map, cooking mode and verification statuses all need stored, edited data | Full | Full |
| Cultural accuracy | Weak: the inherited content is Western-weighted | High | High |
| Speed | Fast to show something | Slowest | About 20% faster than B |
| Recurring cost | $29 to $399 a month | Labour | Labour, slightly less than B |
| Verdict | Not viable | Viable but slower | **Recommended** |

### Estimates for option C

Amended under amendment 6: the six cost types are kept separate, and every figure shows its calculation. These are planning assumptions, to be replaced by the real timings logged during the biryani slice. Your own time on the portfolio is unpaid, so labour is given in hours, not rupees.

#### Unit assumptions

| Cost type | Unit | Assumption | Notes |
| --- | --- | --- | --- |
| Editorial | Dish page (identity, history, origin claims, family links) | 4 h; 3 h at 1,000+ recipes | Templates speed this up |
| Editorial | Regional variant page (region, community, how it differs, cited origin) | 1.5 h |  |
| Editorial | Recipe to “Editorial reviewed” (sources, licence check, fact sheet, writing, source check, editing) | 5 h; 4 h at 1,000+ |  |
| Editorial | Arranging and recording a cultural review | 0.5 h per recipe | The reviewer’s own time is not counted. An optional honorarium is a separate cash decision |
| Editorial overhead | Planning, consistency, corrections queue | 0% up to 100 recipes; 10% at 1,000; 15% at 10,000 | Applied to the editorial subtotal |
| Kitchen testing | One test cook with notes | 2.5 h + ingredients (₹750 average; ₹900 for biryani) | Share of recipes tested: biryani slice 2 of 6; 100 recipes 30%; 1,000 recipes 20%; 10,000 recipes 10% |
| Photography | Shooting and editing during a test cook | 0.5 h per tested recipe | No extra cash: same ingredients |
| Photography | Finding and checking documentary images for a dish page | 0.5 h per dish | Wikimedia Commons, file by file |
| Software engineering | One-time V1 build (see below) | about 385 h | Independent of content volume up to about 1,000 recipes |
| Infrastructure | Domain, hosting, database, images | dishverse.app: ₹1,012 in year 1, about ₹1,658 a year after. Hosting on free tiers while non-commercial | Plan terms and prices for a commercial launch to be checked in Phase 2.6 |
| Maintenance | Corrections, link and licence re-checks | 0.25 h per recipe per year, plus 2 h a month for dependency updates |  |

#### Content effort by scale

All figures are hours. The calculation is shown in each cell.

| Scale | Content assumed | Editorial | Kitchen testing | Photography | Content total | Ingredient cash |
| --- | --- | --- | --- | --- | --- | --- |
| Biryani slice | 1 dish, 6 variants, 6 recipes, 2 tested | 4 + 6×1.5 + 6×5 + 6×0.5 = **46** | 2×2.5 = **5** | 2×0.5 + 1×0.5 = **1.5** | **52.5 h** | 2×₹900 = **₹1,800** |
| 100 recipes | 40 dishes, 100 variants and recipes, 30 tested | 40×4 + 100×1.5 + 100×5 + 100×0.5 = **860** | 30×2.5 = **75** | 30×0.5 + 40×0.5 = **35** | **970 h** | 30×₹750 = **₹22,500** |
| 1,000 recipes | 400 dishes, 1,000 variants and recipes, 200 tested | (400×3 + 1,000×1.5 + 1,000×4 + 1,000×0.5) × 1.10 = **7,920** | 200×2.5 = **500** | 200×0.5 + 400×0.5 = **300** | **8,720 h** (about 4.8 person-years at 1,800 h a year) | 200×₹750 = **₹1.5 lakh** |
| 10,000 recipes | 4,000 dishes, 10,000 variants and recipes, 1,000 tested | (4,000×3 + 10,000×1.5 + 10,000×4 + 10,000×0.5) × 1.15 = **82,800** | 1,000×2.5 = **2,500** | 1,000×0.5 + 4,000×0.5 = **2,500** | **87,800 h** (about 49 person-years) | 1,000×₹750 = **₹7.5 lakh** |

The 10-dish first release and the 30-dish V1 collection are estimated in the Phase 2.4 report, using the same unit assumptions and the actual dish list.

#### Software engineering, infrastructure and maintenance

| Item | Calculation | Estimate |
| --- | --- | --- |
| V1 engineering (one-time) | Data pipeline and licence enforcement 60 + schema and migrations 30 + dish and variant pages 40 + comparison 40 + map 40 + search 30 + cooking mode 35 + SEO, performance and accessibility 40 + tests and CI 30 + editorial status tooling 40 | **about 385 h** (rough; refined in Phase 2.6) |
| Contributor tooling (beyond about 1,000 recipes) | Submission, review queues, reviewer accounts | about 200 to 400 h, not in V1 |
| Infrastructure, year 1 | Domain ₹1,012; hosting, database, images and CI on free tiers | **about ₹1,012** while non-commercial |
| Infrastructure, commercial | Paid hosting plans needed | Not estimated; prices not checked in this phase |
| Maintenance, 100 recipes | 100×0.25 + 12×2 | **about 49 h a year** |
| Maintenance, 1,000 recipes | 1,000×0.25 + 12×2 | **about 274 h a year** |
| Maintenance, 10,000 recipes | 10,000×0.25 + 12×2 | **about 2,524 h a year** |

**What the numbers say:**

- Editorial work is about 90% of content effort at every scale, so APIs or datasets would not change the economics even if their terms allowed it.
- The slice and the 30-dish collection are realistic for one person. 1,000 recipes and above need contributors, reviewers and tooling.
- The real hours from the biryani slice should replace these assumptions before the 30-dish plan is fixed.

## Recommended sources and acquisition strategy

### Primary sources

| Source | Used for |
| --- | --- |
| **Original Dishverse editorial research** | All published recipes, method text, dish and variant descriptions, history write-ups and photos of tested recipes |
| **Wikidata** (CC0) | Dish and ingredient identifiers, multilingual names and aliases, links between dishes, places and cuisines, starting points for variants. Every imported fact is checked before publication |
| **FoodOn** (CC BY 4.0) | Canonical ingredient hierarchy and IDs |
| **USDA FoodData Central** (CC0) | Nutrition values and volume-to-weight conversions |
| **Wikimedia Commons** (per-file licence) | Documentary photos of dishes and regions, checked one by one |

### Secondary sources

| Source | Used for | Condition |
| --- | --- | --- |
| Wikipedia | Research leads and fact checking | Facts only; cite; write original text |
| Japan MAFF | Japanese regional dishes, history, region data | Attribution and “modified” note; permission for third-party recipes and photos |
| Korea data.go.kr datasets | Korean dish names, translations, reference recipes | Confirm portal terms and photo rights first |
| Wikibooks Cookbook | Leads only | CC BY-SA if anything is adapted |
| Public-domain cookbooks | Historical context | Check public-domain status per title |
| IFCT 2017 and INDB | Indian ingredient nutrition and reference recipes | IFCT: cite single values only. INDB: confirm licence first |
| FAO/INFOODS tables | Ingredient nutrition for Africa and the Pacific | Research reference only; never in production (non-commercial licence) |
| Unsplash, Pexels | Decorative images | Never as a photo of a specific dish |

### Sources to avoid

| Source | Reason |
| --- | --- |
| Spoonacular | Terms forbid storing data beyond an hour, building a database and making a competing recipe site |
| Edamam | Web recipes have no instructions, data cannot be cached, automated collection is forbidden |
| TheMealDB content and images | Free key cannot be used in a published app. Many recipes are taken from commercial sites, and image licences are unconfirmed |
| RecipeNLG, Recipe1M+, RecipeDB records | Research-only or unlicensed, scraped from commercial sites. Internal parser testing only |
| Scraping any recipe website, blog or app | Copyright in prose and photos, EU database right, and site terms. Not acceptable even when the recipe is rewritten |
| AI-generated recipes published as tested recipes | Unverified results and safety risk. Breaks the verification model |

### Recommended strategy: option C, hybrid

1. **Build the knowledge skeleton from open data:** import Wikidata items for the 30 launch dishes and their variants, plus their ingredients, into a staging area. Map ingredients to FoodOn and USDA. Store every imported value with its source, licence and date.
2. **Correct the skeleton editorially:** fix wrong origins, split regional variants from protein options, and add missing variants. Dishverse’s corrected data becomes the source of truth, not Wikidata’s.
3. **Write every recipe originally,** using the workflow above.
4. **Take original photos during kitchen testing.** Use checked Commons photos for dish and variant pages until then.
5. **Enforce licences in code:** the publishing step refuses any item whose licence is Restricted, Unsuitable or Unverified, and adds attribution automatically.
6. **Start with biryani,** measure real hours per stage, and re-estimate before committing to the full 30 dishes.

## Risks and unresolved questions

### Risks

| Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- |
| Editorial effort is underestimated and the launch collection stalls | High | High | Measure the biryani slice; reduce the launch collection if needed rather than lower the verification standard |
| Copyrighted wording slips into recipes, including through AI drafts | Medium | High | Write from fact sheets, not from open source pages; plagiarism check at editorial review; AI never used to rewrite a source |
| Wikidata errors are published as fact | High | Medium | Treat Wikidata as a starting point; every published fact needs a cited non-Wikidata source |
| Cultural misrepresentation of a dish or community | Medium | High | Cultural reviewer gate; contested origins recorded as contested; public corrections |
| Western bias returns through convenience | High | High | Regional quotas checked before each release; public coverage page |
| An NC-licensed or unverified dependency blocks a future commercial launch | Medium | Medium | Prevented by the production data policy: NC, research-only and unverified items never enter production |
| Food-safety error in a recipe (undercooked meat, allergens) | Low | High | Safety checklist at editorial review; allergen tagging; temperatures in steps |
| Free hosting tiers do not allow commercial use | Medium | Low now | Re-check plan terms in Phase 2.6 |
| Wrong dish in a stock or Commons photo | Medium | Medium | Photo review step; stock photos never used as “this dish” |

### Unresolved questions

1. **INDB licence:** rechecked on 18 December 2026. The article is CC BY 4.0, but the GitHub repository shows no licence and the data statement grants none. Next step: email the authors before Phase 2.5. Biryani research goes ahead without it.
2. **MAFF commercial use:** the Public Data License 1.0 wording on commercial use was not read in full; only MAFF’s summary page was.
3. **Korean portal terms:** what “no restriction on scope of use” means for commercial reuse, photos and attribution.
4. **IFCT bulk use:** whether NIN would allow ingredient nutrition values to be stored and shown at scale.
5. **TheMealDB supporter price and paid-key terms,** in case a placeholder dataset is needed for UI work.
6. **Spoonacular and Edamam live sample quality** was not tested because no account was created. This does not change the recommendation, since their terms rule them out.
7. **Who the cultural reviewers will be** for each cuisine in the 30-dish collection.
8. **Indian law on recipes specifically:** no Indian case on recipe copyright was found in this phase. The rules above follow the general originality test.
9. **Launch-collection size:** whether to launch with 30 dishes as approved, or a smaller number of fully tested dishes, after the slice is measured.

## Go/no-go recommendation for Phase 2.4

**Go, with conditions.** A reliable, legally usable and culturally accurate database is feasible. It cannot be bought or downloaded; it has to be built with the hybrid approach. Nothing found in this phase requires changing the approved V1 scope.

Conditions for Phase 2.4 (culinary taxonomy and launch collection):

1. Adopt option C, the hybrid strategy, and the five classification labels as project policy.
2. Model regional variants separately from recipe choices such as protein, since Wikidata mixes them.
3. Give every stored item source, licence, attribution and allowed-use fields from the start. The database schema itself waits for Phase 2.6.
4. Apply the catalogue-wide coverage targets when approving the 30-dish launch collection.
5. Try to resolve the INDB licence before Phase 2.5, without blocking original biryani research if it stays unresolved. Identify cultural reviewers for biryani.

No purchases, scraping, pipeline code, schema or application work were done in this phase, and Phase 2.4 will not start without your approval.

## Sources

Each source has its direct URL, the licence and version that applies, the retrieval date, and the evidence relied on. “Stored copy” means the fetch tool returned a cached copy, whose date is given.

| Source | URL | Licence and version | Retrieved | Evidence relied on |
| --- | --- | --- | --- | --- |
| TheMealDB API page | https://www.themealdb.com/api.php | Proprietary terms | 17 Dec 2026 | Test key “1” for development; paid supporter key for publishing apps |
| TheMealDB terms | https://www.themealdb.com/terms_of_use.php | Proprietary terms | 17 Dec 2026 | Copying API content allowed; scraping the site and reselling forbidden |
| TheMealDB live data | https://www.themealdb.com/api/json/v1/1/search.php?s=biryani (and pizza, ramen, empanada, rice pudding, jollof, pudding; filter.php?a=) | As above | 18 Dec 2026 | Record 52805 and the area counts quoted in this report |
| Spoonacular pricing | https://spoonacular.com/food-api/pricing | Proprietary | 17 Dec 2026 | Free 50 points a day; Cook $29, Culinarian $79, Chef $149 |
| Spoonacular terms | https://spoonacular.com/food-api/terms | Proprietary | 17 Dec 2026 | Cache at most 1 hour; only ID, title and image URL stored; no own database or competing site |
| Edamam Recipe Search | https://developer.edamam.com/edamam-recipe-api | Proprietary | 17 Dec 2026 | Plans $9, $99, $399; web recipes without instructions; caching limits; attribution |
| RecipeNLG dataset card | https://huggingface.co/datasets/mbien/recipe_nlg | Custom research licence (PUT) | 17 Dec 2026 | Non-commercial research and educational use only; 2,231,142 recipes |
| Recipe1M+ | http://im2recipe.csail.mit.edu/ | Dataset terms not readable; paper CC BY-NC-SA | Stored copy, December 2026 | Scraped recipes and images; registration required |
| RecipeDB paper | https://pmc.ncbi.nlm.nih.gov/articles/PMC7687679 | Paper CC BY 4.0; database licence not stated | 18 Dec 2026 | 118,171 recipes |
| RecipeDB help page | https://cosylab.iiitd.edu.in/recipedb/howto | Not stated | 18 Dec 2026 | “Over 22 world regions” |
| Wikidata licensing | https://www.wikidata.org/wiki/Wikidata:Licensing | CC0 1.0 | 17 Dec 2026 | Structured data dedicated to the public domain |
| Wikidata Query Service | https://query.wikidata.org/ | CC0 1.0 | 18 Dec 2026 | Labels, subclasses, origins and ingredients for Q271555, Q177, Q234646, Q747457, Q19029, Q816663 |
| Wikimedia Terms of Use | https://foundation.wikimedia.org/wiki/Terms_of_Use/en | Text CC BY-SA 4.0 and GFDL | 17 Dec 2026 | Reuse needs attribution and share-alike |
| Wikibooks Cookbook | https://en.wikibooks.org/wiki/Cookbook:Biryani and the Wikibooks API | CC BY-SA 4.0 | 18 Dec 2026 | Biryani ingredient list; 3,836 pages in Category:Recipes |
| FoodOn | https://ontobee.org/ontology/FOODON | CC BY 4.0 | 18 Dec 2026 | About 39,576 classes |
| MAFF Uchi no Kyodo Ryori | https://www.maff.go.jp/j/keikaku/syokubunka/k_ryouri/ | MAFF terms: Public Data License 1.0 for MAFF content | 17 Dec 2026 | Database scope; regional recipe format |
| MAFF copyright page | https://www.maff.go.jp/j/use/link.html | Public Data License 1.0 | 17 Dec 2026 | Attribution and “modified” note required; photos and third-party material need permission |
| MAFF dish count | https://www.maff.go.jp/j/keikaku/syokubunka/culture/wagohan/articles/2211/spe11_03.html | As above | 18 Dec 2026 | 1,365 dishes |
| MAFF prefecture PDF (example) | https://www.maff.go.jp/j/keikaku/syokubunka/k_ryouri/about/attach/pdf/index-45.pdf | As above; recipe credited to a third-party book | 18 Dec 2026 | Recipe provider credit to a published book |
| Korea MFDS recipe DB | https://www.data.go.kr/data/15060073/openapi.do | Listed as “no restriction on scope of use” | 18 Dec 2026 | Fields, free open API |
| Korea tourism food API | https://www.data.go.kr/data/15174840/openapi.do | Listed as “no restriction on scope of use” (catalogue entry only) | 18 Dec 2026 | Multilingual dish information |
| USDA FoodData Central | https://fdc.nal.usda.gov/api-guide | CC0 1.0 | 17 Dec 2026 | 1,000 requests an hour; bulk downloads |
| IFCT 2017 | https://nin.res.in/ebooks/IFCT2017.pdf | Copyright ICMR-NIN 2017, all rights reserved | 17 Dec 2026 (search result) | 528 foods; no reuse licence |
| INDB article | https://pmc.ncbi.nlm.nih.gov/articles/PMC11277795 | Article CC BY 4.0; no data licence | Stored copy, 11 Nov 2026 | 1,095 foods, 1,014 recipes; data statement names GitHub only |
| INDB repository | https://github.com/lindsayjaacks/Indian-Nutrient-Databank-INDB- | No licence shown | Stored copy, 5 Oct 2026 | Files listed, no LICENSE file visible |
| FAO/INFOODS WAFCT 2019 | https://openknowledge.fao.org/handle/20.500.14283/ca7779b | CC BY-NC-SA 3.0 IGO | 17 Dec 2026 | Licence statement in the user guide |
| Open Food Facts terms | https://world.openfoodfacts.org/terms-of-use | ODbL 1.0 (database), DbCL 1.0 (contents), CC BY-SA (images) | 17 Dec 2026 | Attribution and share-alike |
| US Copyright Office Circular 33 | https://www.copyright.gov/circs/circ33.pdf | US government work | Stored copy, 17 Dec 2026 | Ingredient lists and simple directions not copyrightable |
| US Copyright Office AI report Part 2 | https://www.copyright.gov/newsnet/2025/1060.html | US government work | 17 Dec 2026 | Prompts alone do not make a user the author |
| EU Database Directive 96/9/EC | https://eur-lex.europa.eu/eli/dir/1996/9/oj/eng | EU law | 17 Dec 2026 | Sui generis right; substantial and repeated extraction |
| EU summary of the directive | https://eur-lex.europa.eu/EN/legal-content/summary/legal-protection-databases.html | EU | 17 Dec 2026 | 15-year term |
| Eastern Book Co. v. D.B. Modak | https://api.sci.gov.in/jonew/judis/30019.pdf | Court judgment | 17 Dec 2026 | Indian originality standard for compilations |
| Unsplash licence | https://unsplash.com/license | Unsplash License | 17 Dec 2026 | Free commercial use; no compiling to replicate a similar service |
| Pexels licence | https://www.pexels.com/license/ | Pexels License | Stored copy, 17 Dec 2026 | Free use; listed restrictions |
