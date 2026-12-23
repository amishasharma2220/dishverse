# Dishverse — Phase 2.5: Biryani Culinary Research and Data Preparation

*A world of flavours. A universe of recipes.*

Dec 22, 2026 · Amisha

> Repository copy, exported 22 December 2026. Status: conditionally approved for engineering purposes 22 December 2026; publication requirements carried forward.

Research drafts only. No recipe here has been kitchen tested.

## 1. Executive summary

> **Status:** conditionally approved for engineering purposes on 22 December 2026, after remediation the same day. Publication requirements are carried forward (section 14.3). Phase 2.6 was approved for architecture design only. Nothing was purchased, created online, committed, pushed or deployed.

**What biryani is, as far as the evidence goes.** The name is widely traced to Persian words for rice and frying. The mainstream view is that modern biryani took shape in Mughal court kitchens, but food scholars dispute this, and the Mumtaz Mahal and Timur origin stories have no documentary support. Sources do not agree on a clean line between biryani and pulao, which supports the neutral “Rice dishes” grouping. “Tehri” names two different dishes and should be two records.

**Variants.** Five candidates are **provisionally approved variant identities**: Hyderabadi, Lucknowi (Awadhi), Kolkata, Thalassery and Ambur. **Memoni stays provisional.** Its community recognition was checked separately from the dispute about its spice level (section 3.4). One named Memon cook uses the name, but a Karachi writer reports that the best-known commercial “Memoni biryani” masala was developed from a Memon akhni pulao, so it is still open whether the community treats it as a distinct biryani. **Malabar** and **Arcot** are broader regional labels, not synonyms of Thalassery and Ambur.

**Recipes.** Six original drafts, written from sourced characteristics and not from any published recipe. Hyderabadi and Kolkata are **candidates for Source verified**: their evidence appears to meet the rule, but Amisha has not yet reviewed it, so neither holds that status. The other four are **Draft**. No recipe is editorially reviewed or kitchen tested, and no cultural review has taken place.

**Gaps, stated plainly.**

- No cultural reviewer has been identified. Cultural review and kitchen testing are **pending** for all six variants.
- All 14 sources that lacked a URL were resolved on 22 December: 11 recovered, 2 replaced with independently verifiable sources, 1 dropped (section 9.6). The first version of this report said 13; the correct count was 14.
- Some typical features are still single-source or disputed, including Thalassery’s cashews and raisins (now disputed), Ambur’s chilli-paste base and Ambur’s heat level. The claim matrix in section 9.7 lists every one.
- No research time was measured. All hour figures are estimates.

**Effort and cost.** Actual spending: ₹0. Measured hours: none recorded. Estimated research and writing for biryani: 64 person-hours, against 46.5 under the Phase 2.3 units; 84 hours and an estimated ₹7,200 including future kitchen tests.

**Repository.** The GitHub repository exists, is public and is empty. No local clone was found, so no files were organised. A docs layout is proposed in section 14.

**Decisions taken on 22 December 2026**

1. Hyderabadi, Lucknowi, Kolkata, Thalassery and Ambur are approved as working variant identities. Memoni stays provisional and hidden from public V1 content.
2. All six recipes stay Draft. Hyderabadi and Kolkata remain candidates for Source verified until their original sources have been read and reviewed.
3. The revised research and kitchen-testing estimates are approved for planning only.
4. The 14-file documentation structure is approved.
5. Phase 2.5 is conditionally approved for engineering purposes; the publication requirements in section 14.3 are carried forward.

**Deliverables map**

| # | Deliverable | Section |
| --- | --- | --- |
| 1 | Report | this document |
| 2 | Historical and cultural dossier | 2 |
| 3 | Variant dossiers (6) | 3 |
| 4 | Recipe drafts (6) | 5 |
| 5 | Ingredient dictionary | 6 |
| 6 | Source and claim registry | 9 |
| 7 | Comparison matrix | 4 |
| 8 | Geographic associations | 7 |
| 9 | Media shortlist | 8 |
| 10 | Validation report | 10 |
| 11 | Effort and cost estimates | 11 |
| 12 | Unresolved claims and reviewers | 12 |
| 13 | Phase 2.6 data requirements | 13 |

## 2. Historical and cultural dossier: biryani

This section covers biryani as a dish identity, not any single variant. Every claim carries one of four labels from the Phase 2.4 relationship model: **Established** (documented and not seriously disputed), **Widely held** (the mainstream interpretation, but not proven), **Contested** (credible sources disagree) and **Unsupported** (popular story with no documentary basis found). Source codes (S01 and so on) point to the registry in section 9.

### 2.1 Etymology

| Claim | Status | Sources | Note |
| --- | --- | --- | --- |
| The word comes from Persian, linked to *birinj* (rice) and *biryan* / *beriyan* (fried or roasted) | Widely held | S01, S02, S34 | Every source repeats the same two roots. No source traces the first written use, so the exact derivation stays an interpretation. |
| The name refers to frying the meat or rice before layering | Contested | S26, S34 | One chef-author treats frying as the defining step. This conflicts with Hyderabadi kacchi biryani, where raw marinated meat cooks under the rice. |

### 2.2 Development and spread

| Claim | Status | Sources | Note |
| --- | --- | --- | --- |
| Modern biryani took shape in Mughal court kitchens (1526 to 1857), mixing Persian pulao with Indian spiced rice dishes | Widely held | S01 (citing Collingham), S24 | The mainstream view among food historians. |
| Biryani existed in Persia and did not arrive with the Mughals | Contested | S01 (citing Pushpesh Pant) | A named food scholar disputes the Mughal-arrival story. |
| The earliest Mughal recipe found by one historian dates from Bahadur Shah Zafar’s time (19th century) | Widely held | S01 (citing Rana Safvi) | Reported second hand through Wikipedia. Needs the primary citation before publication. |
| Biryani may have reached South India before the Mughals, through Arab traders | Contested | S01, S27 | Plausible but not documented in any source found. |
| An Indian origin from older meat and rice dishes | Contested | S28 | A minority argument. Recorded so the dish page does not present the Persian route as settled. |
| Mumtaz Mahal invented biryani to feed soldiers | Unsupported | S03, S29 | Repeated widely and labelled a legend by the sources that repeat it. |
| Timur brought biryani to India | Unsupported | S27 | Introduced as “legend has it”. No evidence found. |
| Biryani spread with Mughal governors into the Deccan, Awadh and the Carnatic, then developed regional forms under local rulers | Widely held | S01, S27, S29 | This is the frame used for five of the six variants below. |
| Biryani is the most ordered dish on Indian food delivery apps | Widely held | S01 | Current-state claim. Recheck before publishing, as it changes yearly. |

### 2.3 Relationship with pulao, tehri and other rice dishes

The sources do not agree on a clean line between biryani and pulao. This supports the neutral “Rice dishes” grouping approved on 22 December 2026: biryani, pulao and tehri each belong to it, and none is modelled as the ancestor of another.

| Distinction offered | Who says it | Status |
| --- | --- | --- |
| Biryani is layered; pulao is not | Pratibha Karan, via S30 | Widely held |
| Pulao is plainer, with fewer spices; biryani is spicier and more gravy-like | Sohail Nakhvi and Abdul Halim Sharar, via S30 | Widely held |
| Biryani is a dish on its own; pulao accompanies a larger meal | Colleen Taylor Sen, via S30 | Widely held |
| The line between pulao and biryani is arbitrary | S02 (Wikipedia, Hyderabadi biryani) | Contested |
| In Lucknow, what is sold as biryani is often really yakhni pulao | Two Lucknow vendors in S31; Vir Sanghvi in S32 | Contested |
| Lucknow’s pulao is a simpler version of its dum biryani, so the debate is settled | S33 | Contested |
| Pulao predates biryani | S34 | Widely held |

**Tehri (tahari, tahiri).** Two different dishes share this name, so it is an umbrella word under the Phase 2.4 identity rule.

- In Uttar Pradesh, tehri is a vegetarian rice dish with biryani-like spices, cooked in one pot (S26).
- In Hyderabad, tahari or tahiri names either a meat dish where the rice cooks in the meat, unlike layered biryani (S05), or a vegetable biryani (S06, S29).

Recommendation: create two separate identities (Awadhi tehri; Hyderabadi tahari) and link them with often\_confused\_with. Do not create one “tehri” record.

**Vegetable biryani.** Many cooks reject it as “pulao” (S34), yet it is widely cooked and published. Model it as a recipe under the biryani dish with the vegetarian diet attribute. It is not a separate dish and not a variant.

### 2.4 Cultural context

- Biryani is a celebration dish in all six regions studied: weddings, Eid and family feasts (S07, S10, S24).
- Several sources link specific variants to Muslim communities: Mappila in Malabar, Memon in Gujarat and Sindh, and the Nawabi courts of Awadh, Arcot and Hyderabad. The dish page must not imply biryani is only a Muslim dish. Hindu, Christian and secular restaurant traditions now cook it widely, and vegetarian versions exist.
- Regional pride is strong. Every variant has fans who claim theirs is the “real” biryani (S29, S35). Dishverse should describe each variant on its own terms and avoid ranking them.

## 3. Variant selection and dossiers

### 3.1 Results of the regional variant test

The test from Phase 2.4 has four criteria:

1. The place or community name appears in at least two independent sources.
2. Sources document characteristic differences beyond the choice of protein.
3. The community the name refers to recognises it.
4. It is the same dish (biryani), not a different dish that shares the word.

| Candidate | 1. Name in 2+ independent sources | 2. Documented differences | 3. Community recognition | 4. Same dish | Result |
| --- | --- | --- | --- | --- | --- |
| Hyderabadi | Pass (S02, S04, S23, S27, S35, S44) | Pass: kacchi method, raw meat under rice | Pass: Telangana sources and Hyderabadi writers (S23, S35) | Pass | **Provisionally approved identity** |
| Lucknowi / Awadhi | Pass (S25, S29, S33, S36, S43, S64) | Pass: pakki method, rice cooked in stock, mild spicing | Pass, with a contested naming question (section 2.3) | Pass, but some Lucknow cooks call their own dish yakhni pulao | **Provisionally approved identity**, naming note required |
| Kolkata | Pass (S18, S27, S37, S38, S41, S42) | Pass: potato and egg, light spicing | Pass: Wajid Ali Shah’s descendants and Kolkata writers (S40, S41) | Pass | **Provisionally approved identity** |
| Thalassery | Pass (S08, S09, S11, S51, S12) | Pass: short-grain kaima or jeerakasala rice, not basmati | Pass: Kerala Tourism, local restaurateurs and a former municipal chairperson quoted in S09 | Pass | **Provisionally approved identity** |
| Ambur | Pass (S13, S14, S16, S50, S61) | Pass: seeraga samba rice; meat and rice cooked together (single source) | Pass: Tamil Nadu Tourism, district administration, Ambur restaurant owners (S13, S14, S50) | Pass | **Provisionally approved identity** |
| Memoni | Pass (S17, S18, S19, S20, S29, S57) | Partial: potato and yoghurt base agreed; spice level disputed; overlaps Sindhi biryani | **Unresolved**: see section 3.4 | Open: may be a commercial label over a community pulao (S58) | **Provisional** |

“Provisionally approved identity” approves the variant as a record in the taxonomy. It does not approve every characteristic listed below, and it does not raise any recipe’s status. Memoni stays provisional: it may be stored and researched, but it may not appear in the public release until a Memon community reviewer settles section 3.4.

### 3.2 Malabar and Thalassery are not synonyms

The brief said not to assume Malabar and Thalassery are exact synonyms. The evidence supports keeping them apart.

- TasteAtlas files Thalassery biryani under a broader “Malabar biryani” group (S12).
- Kerala Tourism describes Mappila biriyani across Malabar, with fish, chicken, beef or mutton, and separately names Thalassery dum biryani (S08).
- Recipe blogs use “Malabar”, “Kerala” and “Thalassery” loosely and interchangeably (S47). That is evidence of popular usage, not of identity.
- Malabar is a historical region covering several districts and towns (Kozhikode, Kannur, Malappuram and others). Thalassery is one town in it.

Decision: **Thalassery** is the approved variant. **Malabar biryani** is recorded as a broader regional label, linked to Thalassery with related\_to (a broader regional grouping). It is not an alias of Thalassery. Kozhikode (Calicut) biryani is noted as a separate candidate for the backlog, unresearched.

The same structure applies to **Arcot and Ambur**. The Ranipet district site treats “Arcot biryani” as a generic label for the region’s biryanis, and distinguishes Ambur by its rice and method (S14). Arcot biryani is recorded as a broader historical label, not an alias of Ambur. Vaniyambadi biryani is noted as a closely related backlog candidate (S61).

### 3.3 Variant dossiers

Each dossier separates **typical characteristics** (what the sources say about the variant in general) from the **recipe facts** in section 5 (quantities and times that are specific to Dishverse’s draft). A typical characteristic is never presented as the only correct way.

#### Hyderabadi biryani

- **Region and community:** Hyderabad, Telangana; historically the Hyderabad State of the Asaf Jahi Nizams, in the Deccan. Strongly associated with the Old City.
- **History:** biryani reached the Deccan with Mughal expansion. Folklore credits a cook of the first Nizam, Asaf Jah I, in the mid-18th century, sometimes during a hunting trip (S02). Wikipedia itself calls the exact origin uncertain. Status: Nizam-era development widely held; the specific cook story unsupported.
- **Rice:** long-grain basmati, par-boiled to roughly a third or less of doneness before layering (S23, S35).
- **Proteins:** goat meat most commonly (S02). Chicken, prawn, egg and vegetable versions exist (S06, S44). Beef versions are a distinct sub-tradition (Kalyani biryani, S27, S06).
- **Technique:** two documented styles (S02, S27, S44):
  - *Kacchi* (kachchi gosht ki biryani): raw meat marinated in yoghurt and spices goes into the pot first, under par-cooked rice, and both cook together on dum. This is the style most sources call signature.
  - *Pakki*: meat is cooked first, then layered with rice and finished on dum.
- **Layering:** meat at the bottom of a heavy pot (handi or degh), rice above, fried onions, mint and coriander between or on top. The lid is sealed with dough (S04, S23).
- **Spices and aromatics:** whole spices, ground masala, green chilli, saffron, kewra water and rose water (S27, S23).
- **Fats:** ghee (S23).
- **Flavour and texture:** spicier than Awadhi or Kolkata styles; separate grains; meat tender from the long dum.
- **Occasions:** weddings and celebrations (S02).
- **Accompaniments:** mirchi ka salan and dahi ki chutney or raita (S23, S44).
- **Main difference from the others:** raw meat cooked together with rice under dum.

#### Lucknowi (Awadhi) biryani

- **Region and community:** Lucknow and the historical Awadh region (Uttar Pradesh); the court culture of the Nawabs of Awadh.
- **History:** Awadhi cuisine developed in the Nawabi kitchens between the 18th and mid-19th centuries (S25, S43). The dum pukht method is associated with Nawab Asaf-ud-Daula’s era; one story ties it to famine-relief cooking around the building of the Bara Imambara in the 1780s (S32, S33). Status: Nawabi court development widely held; the famine story is a popular account, recorded as unsupported in detail.
- **Rice:** basmati, often cooked in meat stock (yakhni) before layering.
- **Proteins:** mainly goat meat; chicken common today.
- **Technique:** *pakki*. Meat and rice are cooked separately, then layered and finished on dum in a sealed pot (S25).
- **Spices and aromatics:** whole spices, saffron, kewra and rose water; the flavour is described as subtle rather than hot (S43).
- **Fats:** ghee.
- **Flavour and texture:** fragrant, mild, delicate; meat cooked through before dum.
- **Contested identity note:** some Lucknow cooks say their own dish should be called yakhni pulao (S31), and a well-known critic writes that the Awadh nobility ate pulao while biryani was the working person’s food (S32). The dish page must record that this is debated.
- **Main difference from the others:** stock-cooked rice and a pakki method, with restrained spicing.

#### Kolkata biryani

- **Region and community:** Kolkata and its suburbs, especially Metiabruz; now eaten across West Bengal (S42).
- **History:** Wajid Ali Shah, the last Nawab of Awadh, was deposed by the East India Company in 1856 and settled at Metiabruz with his household and cooks (S37, S38, S40). Status: the exile is an established historical fact. The style developed from Awadhi cooking in the 1850s and 1860s (S42): widely held.
- **Why the potato:** contested. One account says the potato stretched an expensive dish during financial hardship (S48, S32 citing Pritha Sen). Wajid Ali Shah’s descendant Manzilat Fatima rejects this and calls it a deliberate innovation, as potatoes were then a new and valued ingredient (S37, S40). A 2026 article argues the economy story may be wrong (S41). The dish page must present both views.
- **Rice:** basmati or a long-grain aromatic rice.
- **Proteins:** goat meat or chicken, plus a boiled egg (S37, S42).
- **Characteristic ingredients:** potato (described as essential by local eaters, S29), egg, light spicing, sweet aromatics such as kewra, rose water or mitha attar.
- **Technique:** pakki, like Lucknow.
- **Flavour and texture:** mild, faintly sweet and perfumed, less hot than Hyderabadi (S40, S45).
- **Main difference from the others:** potato and egg, and the perfumed, mild profile.

#### Thalassery biryani

- **Region and community:** Thalassery, Kannur district, in the historical Malabar region of north Kerala; associated with the Mappila (Malabar Muslim) community (S07, S08).
- **History:** associated with Mappila wedding cooking. Writer MN Karassery credits the Kutchi Memon traders with popularising biryani in the area (S09). Status: Mappila association established; the Memon trading link is a single-source claim (S09). Kerala Tourism also names Paris Restaurant, founded in 1942, as where the dish’s story began (S54): a single-source origin claim.
- **Rice:** short-grain aromatic kaima or jeerakasala rice, not basmati. Kerala Tourism notes the rice is grown in Wayanad (S07, S08, S09).
- **Proteins:** chicken most common; mutton, beef and fish versions exist (S08).
- **Technique:** described as pakki: masala and rice cooked separately, then layered and finished on dum. A restaurateur describes charcoal placed on the lid (S09, S11 citing Ummi Abdulla).
- **Characteristic ingredients:** ghee, fried onions, fennel and other whole spices (S51; fennel is single-source). Cashews and raisins are disputed: a travel guide lists them and a food feature mentions dry fruits (S51, S52), while a Thalassery-born film-maker quoted by Gulf News says raisins go against the dish (S53).
- **Flavour and texture:** mild rather than fiery (S09); the small grains keep shape and absorb ghee.
- **Occasions:** weddings (S07).
- **Main difference from the others:** the short-grain rice.

#### Ambur biryani

- **Region and community:** Ambur, Tirupattur district, Tamil Nadu, and the nearby town of Vaniyambadi. Linked to the Nawabs of Arcot (S13, S16, S61).
- **History:** Tamil Nadu Tourism attributes the recipe to Hussain Baig, a cook to the Nawab of Arcot (S13). Another source names Hasin Baig, founder of the Ambur Star Briyani restaurant (S16). A third source credits a cook named Hussain with the biryani that grew into the Star Biryani restaurants (S56). This suggests one person whose name is transliterated two ways, but it is not confirmed.
- **Rice:** seeraga samba (jeera samba), a short-grain rice (S13, S14). One source says basmati is also used (S16).
- **Proteins:** goat meat most commonly; chicken common.
- **Technique:** meat and rice cooked together in one pot (S14), with dum finishing.
- **Characteristic ingredients:** a paste of dried red chillies, plenty of mint and coriander, and curd (S13).
- **Flavour and texture:** described as milder by Tamil Nadu Tourism (S13), but as hot, with plenty of chilli, by Dawn (S57): disputed.
- **Accompaniments:** brinjal curry (ennai kathirikai) and onion or cucumber raita (S13).
- **Main difference from the others:** seeraga samba rice cooked in the meat masala, with a red chilli paste base.

#### Memoni biryani (provisional)

- **Region and community:** the Memon community, with roots in Sindh, Kutch, Kathiawar and Gujarat; after 1947 many Memons settled in Karachi (S17, S19, S21, S22).
- **History:** sources agree it is a Memon community dish. They disagree on its home: Saveur places the origin in Sindh (S17); SOCH and Arab News point to Gujarat and Kutch (S19, S21). Mint describes a migration from Sindh to Kutch in the 15th century (S22), which may reconcile the two. Status: contested.
- **Rice:** long-grain basmati.
- **Proteins:** usually lamb or goat (S18).
- **Characteristic ingredients:** yoghurt, fried onions and potatoes, with fewer tomatoes than Sindhi biryani (S18).
- **Spice level:** contested. A Karachi source describes it with strong spicing, “tez masala” (S29). A 2018 Indian source describes minimal oil and spice and a lot of saffron (S20). These may describe Karachi and Mumbai sub-traditions. A community reviewer must decide what the page says.
- **Relationship:** often\_confused\_with Sindhi biryani, which also uses potatoes. Kept as separate identities.
- **Occasions:** weddings and festivals (S10).
- **Main difference from the others:** unresolved until review; potato plus yoghurt-based masala are the most consistent features.

### 3.4 Memoni biryani: community recognition, checked separately from flavour

Criterion 3 asks whether the Memon community itself recognises “Memoni biryani” as its dish. That question is separate from how spicy the dish is, so the evidence is split in two.

**Recognition evidence**

| Evidence | Source | What it shows | Weight |
| --- | --- | --- | --- |
| A home chef who runs Cutchi Memoni Table, cooking the dish for 25 years, names it “Cutchi Memoni biryani” | S20 (The Asian Age, 2018) | A community member uses the name | Strong but single |
| Karachi biryani sellers list “Memoni or Gujarati” as a type | S58 (Fifty Two) | The name is recognised in Karachi’s trade | Moderate |
| The best-known commercial Memoni biryani masala was developed from the akhni pulao of Bantva Memons | S58 | The commercial label may rest on a community pulao | Raises doubt |
| Sindhi cooks say Sindhi biryani is not part of their tradition and is known from spice packets | S59 (Arab News, 2022) | A parallel case where a community name was applied commercially | Context only |
| A Memon community website lists a home-style biryani as a Memon celebration dish, without the “Memoni” name | S60 | Biryani is cooked by Memons; the name is not used there | Weak |
| Food sites say it is served at Memon weddings and festivals | S10, S19 | Repeats; no named community source | Weak |

**Finding.** The name is used by at least one named community cook and by Karachi’s biryani trade. No Memon community organisation was found using it, and one credible account ties the commercial version to a pulao. Criterion 3 is **unresolved**, not failed.

**Flavour evidence (kept separate)**

- Spicy: Dawn (S29, S57), SOCH (S19), The Better India (S64).
- Mild, with little oil and much saffron: the community cook in S20.
- A likely explanation, to be tested with a reviewer: the spicy accounts describe the Karachi commercial style; the mild account describes one home cook’s recipe reported in an Indian newspaper.

**What a reviewer must answer**

1. Do Memon families call this dish “Memoni biryani”, or akhni, or simply biryani?
2. Is it distinct from Sindhi biryani and from the commercial “Bombay” style?
3. Do Cutchi, Halari and Bantva Memons make it differently?

## 4. Comparison matrix

Two tables. The first holds **sourced** characteristics only. The second holds **recipe-specific** facts from the Dishverse drafts in section 5, which no source supports and which must never be shown as “how this variant is made”. Markers: **—** means no source found (missing); **⚑** means sources disagree (disputed, see section 12).

### 4.1 Sourced characteristics

|  | Hyderabadi | Lucknowi | Kolkata | Thalassery | Ambur | Memoni (provisional) |
| --- | --- | --- | --- | --- | --- | --- |
| Rice | Basmati, long grain | Basmati, long grain | Basmati or long-grain aromatic | Kaima / jeerakasala, short grain | Seeraga samba, short grain ⚑ (basmati also reported) | Basmati, long grain |
| Usual protein | Goat | Goat | Goat or chicken | Chicken | Goat | Lamb or goat |
| Method | Kacchi (signature) or pakki | Pakki | Pakki | Pakki | One pot, meat and rice together | — |
| Rice cooked in | Water, then dum over raw meat | Meat stock | Stock or water ⚑ | Water with ghee and whole spices | The meat masala | — |
| Distinctive additions | Kewra, rose water, saffron, mint | Kewra, saffron | Potato, egg, attar | Fried onions; cashews and raisins ⚑ | Dried red chilli paste, mint | Potato, yoghurt, fried onions |
| Heat level | Hot | Mild | Mild | Mild | Medium ⚑ (“milder” in S13) | ⚑ hot vs mild |
| Main fat | Ghee | Ghee | Ghee ⚑ (oil in some homes) | Ghee | Oil ⚑ | — |
| Tomato | — | Not used | Not used | Small amount ⚑ | Small amount | Fewer than Sindhi biryani |
| Usual side | Mirchi ka salan, dahi chutney | — | — | Pickle, chutney ⚑ | Brinjal curry, raita | — |
| Cultural setting | Nizam-era court, now city-wide | Nawabi court of Awadh | Exiled Awadh court at Metiabruz | Mappila weddings | Arcot nawabs, Ambur–Vaniyambadi cooks | Memon community weddings |

### 4.2 Shared and distinctive ingredients

- **Shared by all six:** rice, meat (or the vegetable in a veg recipe), onion, yoghurt or curd, whole spices (green cardamom, cloves, cinnamon or cassia, bay leaf), ginger and garlic, salt, a cooking fat.
- **Shared by most:** saffron, mint, coriander leaves, green chilli, fried onions (birista).
- **Distinctive to one variant in this set:** potato and boiled egg (Kolkata; potato also in Memoni); short-grain rice (Thalassery and Ambur, but two different rice varieties); red chilli paste (Ambur); raw meat under rice (Hyderabadi kacchi); meat stock for the rice (Lucknowi).

### 4.3 Recipe-specific facts (Dishverse drafts, not sourced, not tested)

|  | Hyderabadi | Lucknowi | Kolkata | Thalassery | Ambur | Memoni |
| --- | --- | --- | --- | --- | --- | --- |
| Yield | 6 servings | 6 | 6 | 6 | 6 | 6 |
| Active time | 75 min | 90 min | 90 min | 75 min | 60 min | 80 min |
| Cooking time | 70 min | 110 min | 100 min | 60 min | 55 min | 75 min |
| Resting or marinating | 4 h marinade + 10 min rest | 1 h marinade + 10 min rest | 2 h marinade + 10 min rest | 1 h marinade + 5 min rest | 1 h marinade + 10 min rest | 2 h marinade + 10 min rest |
| Total | about 6 h 35 min | about 4 h 30 min | about 5 h 30 min | about 3 h 20 min | about 3 h 05 min | about 4 h 45 min |
| Difficulty | Hard (kacchi timing) | Hard | Hard | Medium | Medium | Medium |

Times are estimates drawn from the method, not measured. They become recipe facts only after a kitchen test.

## 5. Recipe drafts

### 5.1 Rules these drafts follow

- **Original.** Each recipe was written from the sourced characteristics in section 3, not from any published recipe. No source recipe was open while drafting, and no source’s ingredient list, quantities, step order or wording was copied. Quantities are Dishverse’s own working estimates.
- **Not tested.** None of these recipes has been cooked. Times, yields and quantities are estimates and may be wrong. Nothing here may be labelled Kitchen tested or Editorial reviewed.
- **Ingredient lines** use the Phase 2.4 model: canonical ingredient, then form, quantity, unit and preparation state. Canonical ids match the dictionary in section 6.
- **Allergen status** uses contains, does not contain or unknown. A spice blend or attar without a declared composition is **unknown**, never assumed free of allergens.

### 5.2 Status of each draft

The Source verified rule: every characteristic claim the recipe relies on is supported by at least two independent sources, three preferred, with repeats of one claim counted once. Optional items are exempt but must be labelled optional.

| Recipe | Calculated status | Reason |
| --- | --- | --- |
| Hyderabadi kacchi gosht biryani | **Candidate for Source verified** (evidence not yet reviewed) | Kacchi method, basmati, dough seal, saffron, kewra, mint and fried onions each have 2+ independent sources (section 9.7) |
| Lucknowi (Awadhi) mutton biryani | **Draft** | Method is sourced, but whether Lucknow’s dish is biryani or yakhni pulao is disputed (section 2.3) |
| Kolkata mutton biryani | **Candidate for Source verified** (evidence not yet reviewed) | Potato, egg, pakki method and mild profile each have 2+ sources. Mitha attar is single-source, so it is optional |
| Thalassery chicken biryani | **Draft** | Rice and pakki method are verified. Cashews and raisins are disputed; fennel and charcoal on the lid are single-source |
| Ambur mutton biryani | **Draft** | Seeraga samba is verified. The one-pot method and the chilli-paste base are single-source; heat level is disputed |
| Memoni mutton biryani | **Draft** (variant is provisional) | Community recognition unresolved; spice level disputed (section 3.4) |

No recipe holds Source verified yet. Two are candidates, and they become Source verified only if Amisha’s review of their evidence agrees. Cultural review and kitchen testing are pending for all six.

### 5.3 Hyderabadi kacchi gosht biryani

**Yield** 6 servings · **Active** 75 min · **Cooking** 70 min · **Marinating** 4 h · **Resting** 10 min · **Total** about 6 h 35 min · **Difficulty** Hard

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Fried onions | onion · fresh | 450 | g | thinly sliced |
| Fried onions | neutral oil | 250 | ml | for frying, reserved after use |
| Marinade | goat meat · bone-in curry cut | 1 | kg | 5 cm pieces, patted dry |
| Marinade | yoghurt · plain, whole milk | 250 | g | whisked smooth |
| Marinade | ginger-garlic paste | 30 | g | fresh paste |
| Marinade | red chilli powder | 2 | tsp | ground |
| Marinade | turmeric · ground | 0.5 | tsp | ground |
| Marinade | garam masala · blend | 1.5 | tsp | ground |
| Marinade | green chilli · fresh | 4 | whole | slit lengthwise |
| Marinade | mint · fresh leaves | 20 | g | chopped |
| Marinade | coriander · fresh leaves | 20 | g | chopped |
| Marinade | lemon juice | 2 | tbsp | fresh |
| Marinade | salt | 2 | tsp | fine |
| Rice | basmati rice · aged, raw | 600 | g | rinsed until clear, soaked 30 min, drained |
| Rice | water | 4 | l | for boiling |
| Rice | salt | 2 | tbsp | for the boiling water |
| Rice | green cardamom · whole | 4 | pods | lightly crushed |
| Rice | clove · whole | 4 | whole |  |
| Rice | cinnamon · stick | 5 | cm |  |
| Rice | Indian bay leaf | 2 | leaves |  |
| Rice | shahi jeera · whole | 1 | tsp |  |
| Finishing | ghee | 6 | tbsp | melted; 3 for the pot base, 3 for the top |
| Finishing | saffron · threads | 0.25 | g | soaked in 60 ml warm milk for 15 min |
| Finishing | milk · whole | 60 | ml | warm |
| Finishing | kewra water | 1 | tsp |  |
| Finishing | rose water | 1 | tsp |  |
| Finishing | mint, coriander · fresh leaves | 10 each | g | torn |
| Seal | wheat flour | 150 | g | mixed with water to a stiff dough |

**Steps**

1. Fry the sliced onions in the oil over medium heat, stirring often, until deep golden and crisp, about 20 minutes. Lift out and spread on paper. Keep the oil.
2. Mix every marinade ingredient with half the fried onions and 2 tbsp of the reserved oil. Coat the meat, cover and refrigerate for 4 hours at 5 °C or below.
3. Take the meat out 30 minutes before cooking. Spread 3 tbsp ghee in a heavy, wide pot with a tight lid. Add the meat and all the marinade in an even layer.
4. Bring the water to a rolling boil with the salt and whole spices. Add the drained rice and boil for about 4 minutes, until a grain breaks with a firm white centre (roughly one third cooked). Drain at once.
5. Spread half the rice over the meat. Scatter half the herbs and half the remaining fried onions. Add the rest of the rice, then the saffron milk, kewra water, rose water, remaining herbs, onions and 3 tbsp ghee.
6. Roll the dough into a rope and press it around the rim. Close the lid firmly onto it.
7. Cook on medium-high heat for 10 minutes. Then set the pot on a flat griddle (tawa) over the lowest heat for 50 minutes.
8. Rest off the heat, still sealed, for 10 minutes. Break the seal away from you to avoid the steam.
9. Check the thickest piece of meat: it must be tender and at least 63 °C in the centre. If not, reseal and cook 10 minutes more on low.
10. Serve by scooping down to the bottom so each plate gets rice and meat.

**Equipment** heavy-bottomed pot (handi) of at least 5 l with lid · flat griddle · large pan for boiling rice · colander · probe thermometer

**Techniques** deep frying (birista), marinating, par-boiling, layering, dum (sealed slow cooking)

**Food safety** Kacchi is the riskiest method in this set because raw meat must cook through under the rice. Use small, even pieces and check the temperature (step 9). Keep marinating meat refrigerated. Do not leave cooked biryani at room temperature for more than 2 hours: cooked rice can carry *Bacillus cereus*.

**Diet and allergens** Not vegetarian. Contains: milk (yoghurt, ghee, milk). Wheat: used only in the seal, not eaten, but crumbs can fall in, so recorded as “may contain wheat”. Garam masala: unknown (composite blend). Does not contain: egg, peanuts, tree nuts, shellfish, fish, soy, sesame, as far as the listed single ingredients go.

**Scaling** Tested range: none. Proposed safe range 0.5× to 1.5× in one pot. Above that, use two pots: kacchi depends on the depth of meat under the rice, and a deeper layer may not cook through.

**Sources for characteristic claims** S02, S04, S23, S27, S44.

### 5.4 Lucknowi (Awadhi) mutton biryani

**Yield** 6 · **Active** 90 min · **Cooking** 110 min · **Marinating** 1 h · **Resting** 10 min · **Total** about 4 h 30 min (marinade overlaps onion frying) · **Difficulty** Hard

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Marinade | goat meat · bone-in curry cut | 1 | kg | 5 cm pieces |
| Marinade | yoghurt · plain, whole milk | 200 | g | whisked |
| Marinade | ginger-garlic paste | 30 | g |  |
| Marinade | salt | 1.5 | tsp |  |
| Stock (yakhni) | water | 2 | l |  |
| Stock | onion · fresh | 150 | g | halved |
| Stock | spice bundle (potli): fennel seeds 1 tbsp, coriander seeds 1 tbsp, green cardamom 6, cloves 6, black peppercorns 1 tsp, cinnamon 5 cm, black cardamom 1, Indian bay leaf 2 | 1 | bundle | tied in muslin |
| Meat finish | ghee | 4 | tbsp |  |
| Meat finish | fried onions | 80 | g | ground to a paste |
| Meat finish | green cardamom · ground | 0.5 | tsp |  |
| Meat finish | mace · ground | 0.25 | tsp |  |
| Rice | basmati rice · aged, raw | 600 | g | rinsed, soaked 30 min, drained |
| Finishing | saffron · threads | 0.25 | g | soaked in 60 ml warm milk |
| Finishing | kewra water | 1 | tsp |  |
| Finishing | ghee | 3 | tbsp | melted |
| Finishing | fried onions | 40 | g |  |
| Seal | wheat flour | 150 | g | stiff dough |

(Fried onions: make 120 g from about 500 g sliced onion and frying oil, as in 5.3 step 1.)

**Steps**

1. Marinate the meat for 1 hour in the fridge. Meanwhile fry the onions.
2. Put the meat and marinade, water, halved onion and spice bundle in a large pot. Simmer gently, partly covered, for about 60 minutes until the meat is nearly tender.
3. Lift out the meat. Strain the stock and discard the bundle and onion. You need about 1.5 l of stock; top up with water if short.
4. Heat 4 tbsp ghee, add the meat, onion paste, cardamom and mace and 200 ml of stock. Cook for 15 minutes until the sauce clings to the meat. Salt to taste.
5. Bring the rest of the stock to the boil, add the rice and cook for 7 to 8 minutes until about 70% done. Drain, keeping any stock.
6. Layer the meat, then the rice, in a heavy pot. Pour over the saffron milk, kewra and ghee, and add the fried onions.
7. Seal with dough and cook on the lowest heat over a griddle for 25 minutes. Rest 10 minutes before opening.

**Equipment** two large pots (one heavy with lid) · muslin · strainer · griddle

**Techniques** yakhni (stock making), bhunao (finishing meat in fat), par-boiling in stock, layering, dum

**Food safety** Cool any leftover stock quickly and refrigerate within 2 hours. Same rice warning as 5.3.

**Diet and allergens** Not vegetarian. Contains milk. May contain wheat (seal). No composite blends used, so no unknown status.

**Scaling** 0.5× to 2×. The stock step scales easily; the dum step needs a pot wide enough to keep the rice layer under 8 cm deep.

**Sources** S25, S33, S36, S43. Identity note: S31, S32.

### 5.5 Kolkata mutton biryani

**Yield** 6 · **Active** 90 min · **Cooking** 100 min · **Marinating** 2 h · **Resting** 10 min · **Total** about 5 h 30 min · **Difficulty** Hard

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Marinade | goat meat · bone-in curry cut | 1 | kg | 6 large pieces plus smaller ones |
| Marinade | yoghurt · plain, whole milk | 250 | g |  |
| Marinade | ginger paste | 20 | g |  |
| Marinade | garlic paste | 15 | g |  |
| Marinade | Kashmiri red chilli powder | 1 | tsp |  |
| Marinade | sugar | 1 | tsp |  |
| Marinade | salt | 2 | tsp |  |
| Potato and egg | potato · waxy | 600 | g | 6 medium, peeled, halved, pricked |
| Potato and egg | turmeric · ground | 0.5 | tsp | rubbed on the potatoes with a little salt |
| Potato and egg | egg · hen, large | 6 | whole | hard-boiled 10 min, peeled |
| Meat | ghee | 4 | tbsp |  |
| Meat | fried onions | 60 | g | crushed |
| Meat | mace, nutmeg · ground | 0.25 each | tsp |  |
| Meat | green cardamom · ground | 0.5 | tsp |  |
| Meat | white pepper · ground | 0.5 | tsp |  |
| Rice | basmati rice · aged, raw | 600 | g | soaked 30 min |
| Rice | whole spices: green cardamom 4, cloves 4, cinnamon 5 cm, Indian bay leaf 2 |  |  |  |
| Finishing | saffron · threads | 0.25 | g | in 80 ml warm milk |
| Finishing | kewra water, rose water | 1 each | tsp |  |
| Finishing | mitha attar · food grade (optional) | 2 | drops |  |
| Finishing | ghee | 3 | tbsp |  |
| Seal | wheat flour | 150 | g | stiff dough |

**Steps**

1. Marinate the meat for 2 hours in the fridge. Boil and peel the eggs. Fry the onions.
2. Fry the potatoes in 2 tbsp ghee until golden all over, about 10 minutes. Set aside.
3. Heat 4 tbsp ghee, add the meat and marinade, cover and cook on low for about 70 minutes, stirring now and then, until tender. Add the potatoes for the last 15 minutes so they finish cooking in the sauce. Stir in the crushed fried onions and ground spices.
4. Par-boil the rice with the whole spices for about 6 minutes, to roughly 70%. Drain.
5. In a heavy pot, layer meat and potatoes, tuck in the eggs, then cover with the rice. Add saffron milk, kewra, rose water, attar if used, and ghee.
6. Seal and cook on the lowest heat for 20 minutes. Rest 10 minutes.
7. Serve so that each plate gets at least one piece of meat, one potato and one egg.

**Equipment** heavy pot with lid · frying pan · saucepan for eggs · griddle

**Techniques** marinating, shallow frying, slow braising, par-boiling, layering, dum

**Food safety** Potatoes must be cooked through before the dum step; dum alone may not soften raw potato. Rice warning as above.

**Diet and allergens** Not vegetarian. Contains milk and egg. May contain wheat (seal). Mitha attar: unknown (composite, composition not declared); optional.

**Scaling** 0.5× to 2×. The number of eggs and potatoes scales by servings, not by weight.

**Sources** S27, S37, S38, S40, S42, S45. Potato history: S37, S41, S48.

### 5.6 Thalassery chicken biryani

**Yield** 6 · **Active** 75 min · **Cooking** 60 min · **Marinating** 1 h · **Resting** 5 min · **Total** about 3 h 20 min · **Difficulty** Medium

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Marinade | chicken · bone-in curry cut | 1 | kg | 12 pieces, skin off |
| Marinade | turmeric · ground | 0.5 | tsp |  |
| Marinade | salt | 1.5 | tsp |  |
| Masala | ghee and coconut oil, mixed | 4 | tbsp |  |
| Masala | onion · fresh | 450 | g | thinly sliced |
| Masala | green chilli · fresh | 6 | whole | crushed |
| Masala | ginger | 25 | g | crushed |
| Masala | garlic | 20 | g | crushed |
| Masala | tomato · fresh | 100 | g | chopped |
| Masala | yoghurt · plain | 100 | g |  |
| Masala | fennel seeds · ground | 1 | tsp |  |
| Masala | garam masala · blend | 1 | tsp |  |
| Masala | mint, coriander · fresh leaves | 20 each | g | chopped |
| Rice | kaima (jeerakasala) rice · raw | 600 | g | rinsed gently, drained 20 min |
| Rice | ghee | 3 | tbsp |  |
| Rice | whole spices: green cardamom 4, cloves 4, cinnamon 5 cm |  |  |  |
| Rice | water | 1.05 | l | boiling |
| Rice | lemon juice | 1 | tsp |  |
| Rice | salt | 1.5 | tsp |  |
| Garnish | ghee | 2 | tbsp |  |
| Garnish | cashew nuts (optional, disputed) | 40 | g | halved |
| Garnish | raisins · golden (optional, disputed) | 30 | g |  |
| Garnish | fried onions | 60 | g |  |

**Steps**

1. Rub the chicken with turmeric and salt and refrigerate for 1 hour.
2. Fry the onions in the ghee and coconut oil until golden. Add chilli, ginger and garlic, then tomato, and cook until soft. Add the chicken, yoghurt, fennel and garam masala. Cover and cook for about 25 minutes until the chicken is done (74 °C at the bone). Stir in the herbs.
3. In another pot, heat 3 tbsp ghee and fry the whole spices for 30 seconds. Add the drained rice and stir gently for 2 minutes. Pour in the boiling water, lemon juice and salt. Cover and cook on low for 12 to 15 minutes until the water is absorbed.
4. Fry the cashews and raisins in 2 tbsp ghee until the cashews are golden.
5. Spread the rice over the chicken masala, or layer them in a third pot. Top with cashews, raisins and fried onions. Cover tightly and leave on the lowest heat for 15 minutes.
6. Rest 5 minutes, then serve.

**Equipment** two heavy pots with lids · small frying pan · thermometer

**Techniques** shallow frying, braising, absorption cooking, layering, dum

**Food safety** Chicken to 74 °C before layering. Rice warning as above.

**Diet and allergens** Not vegetarian. Contains milk. Contains tree nuts (cashew) only when the optional garnish is used. Garam masala: unknown. No wheat seal in this method.

**Scaling** 0.5× to 2×. Short-grain rice breaks if stirred in large batches; above 2× cook the rice in two pots.

**Sources** S07, S08, S09, S11, S51. Disputed items (cashew, raisin) and single-source items (fennel, charcoal on the lid) keep this recipe at Draft. The garnish is optional so the recipe can be cooked either way.

### 5.7 Ambur mutton biryani

**Yield** 6 · **Active** 60 min · **Cooking** 55 min · **Marinating** 1 h · **Resting** 10 min · **Total** about 3 h 05 min · **Difficulty** Medium

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Chilli paste | dried red chilli · whole | 12 | whole | stems removed, soaked in hot water 20 min |
| Chilli paste | ginger | 25 | g | peeled |
| Chilli paste | garlic | 25 | g | peeled |
| Marinade | goat meat · bone-in curry cut | 1 | kg | small pieces |
| Marinade | curd (yoghurt) · plain | 200 | g |  |
| Marinade | salt | 2 | tsp |  |
| Base | neutral oil | 100 | ml |  |
| Base | ghee | 2 | tbsp |  |
| Base | whole spices: cinnamon 5 cm, cloves 4, green cardamom 4, Indian bay leaf 1 |  |  |  |
| Base | onion · fresh | 300 | g | sliced |
| Base | tomato · fresh | 200 | g | chopped |
| Base | mint, coriander · fresh leaves | 30 each | g | chopped |
| Rice | seeraga samba rice · raw | 600 | g | rinsed, soaked 20 min, drained |
| Rice | lemon juice | 1 | tbsp |  |
| Rice | water | 900 | ml | measured together with the meat liquid (see step 4) |

**Steps**

1. Grind the soaked chillies with ginger and garlic to a smooth paste. Mix half the paste with the curd and salt, coat the meat and refrigerate for 1 hour.
2. Heat the oil and ghee in a wide heavy pot. Fry the whole spices briefly, then the onions until soft and golden. Add the rest of the chilli paste and cook until the oil separates. Add tomatoes and half the herbs and cook down.
3. Add the meat with its marinade and 300 ml water. Cover and simmer for about 35 minutes until the meat is about 80% tender.
4. Measure the liquid in the pot by eye against the rice: you want 900 ml in total. Add water to reach it, bring to the boil, add the rice, lemon juice and remaining herbs. Cover and cook on low for about 12 minutes until most of the liquid is gone.
5. Close the lid tightly (seal with foil if it is loose) and leave on the lowest heat for 8 minutes. Rest 10 minutes.
6. Serve with brinjal curry and onion raita, as the official tourism source describes.

**Equipment** wide heavy pot with lid · blender or grinder

**Techniques** paste grinding, tempering, braising, one-pot absorption, dum

**Food safety** Meat must be tender and at least 63 °C at the centre after the rice step. Rice warning as above.

**Diet and allergens** Not vegetarian. Contains milk. No composite blends, no wheat seal.

**Scaling** 0.5× to 1.5×. One-pot absorption is sensitive to pot width: a different pot changes evaporation, so the liquid measure must be retested at any new size.

**Sources** S13, S14, S16, S50, S61. Chilli paste and one-pot method: one source each.

### 5.8 Memoni mutton biryani (provisional)

**Yield** 6 · **Active** 80 min · **Cooking** 75 min · **Marinating** 2 h · **Resting** 10 min · **Total** about 4 h 45 min · **Difficulty** Medium

The spice level here is set in the middle on purpose, because sources disagree (section 3.3). A Memon community reviewer must confirm or change it before this draft moves on.

| Group | Ingredient (canonical · form) | Qty | Unit | Preparation state |
| --- | --- | --- | --- | --- |
| Marinade | goat or lamb meat · bone-in curry cut | 1 | kg |  |
| Marinade | yoghurt · plain | 300 | g |  |
| Marinade | ginger-garlic paste | 30 | g |  |
| Marinade | red chilli powder | 1.5 | tsp |  |
| Marinade | coriander seeds · ground | 1 | tbsp |  |
| Marinade | cumin seeds · ground | 1 | tsp |  |
| Marinade | turmeric · ground | 0.5 | tsp |  |
| Marinade | salt | 2 | tsp |  |
| Marinade | green chilli · fresh | 4 | whole | slit |
| Base | onion · fresh | 450 | g | sliced, fried crisp (birista) |
| Base | neutral oil | 150 | ml | for frying |
| Base | tomato · fresh | 200 | g | chopped |
| Base | potato · waxy | 400 | g | 4 medium, peeled, halved, fried golden |
| Rice | basmati rice · aged, raw | 600 | g | soaked 30 min |
| Rice | whole spices: cloves 4, green cardamom 4, cinnamon 5 cm, black peppercorns 0.5 tsp |  |  |  |
| Finishing | saffron · threads | 0.25 | g | in 60 ml warm milk |
| Finishing | mint, coriander · fresh leaves | 15 each | g |  |
| Finishing | ghee | 2 | tbsp |  |

**Steps**

1. Marinate the meat for 2 hours in the fridge.
2. Fry the onions in the oil until crisp. Fry the potato halves in the same oil until golden; set aside.
3. In 4 tbsp of the onion oil, cook the meat and marinade with the tomatoes and half the fried onions, crushed. Cover and cook on low for about 50 minutes until tender. Add the potatoes for the last 15 minutes.
4. Par-boil the rice with the whole spices for about 6 minutes, to roughly 70%. Drain.
5. Layer the meat and potatoes, then the rice, herbs, remaining onions, saffron milk and ghee. Cover tightly and cook on the lowest heat for 15 minutes. Rest 10 minutes.

**Equipment** heavy pot with lid · frying pan · griddle

**Techniques** marinating, deep frying, braising, par-boiling, layering, dum

**Food safety** As for 5.5. Rice warning as above.

**Diet and allergens** Not vegetarian. Contains milk. No composite blends, no wheat seal.

**Scaling** 0.5× to 2×.

**Sources** S17, S18, S19, S20, S21, S29. Disputed items: spice level (S20 vs S29).

## 6. Preliminary ingredient dictionary

This is a working list for the six biryani drafts, not a finished dictionary. Hindi names are given in Devanagari and in Roman script. Regional names are marked with their language. Every alias still needs a native-speaker check before publication; aliases are the most error-prone part of the data.

### 6.1 Rice

| Canonical id | Forms | English aliases | Hindi | Regional aliases | Comparison notes |
| --- | --- | --- | --- | --- | --- |
| `rice.basmati` | raw, aged raw; par-boiled (state) | basmati | बासमती चावल (basmati chawal) | Urdu: basmati | Aged and new basmati are forms of one ingredient, not different ingredients |
| `rice.jeerakasala` | raw | kaima rice, jeerakasala | — (no common Hindi name) | Malayalam: ജീരകശാല (jeerakasala), കൈമ (kaima) | **Related to** seeraga samba (both short-grain aromatic), never an exact match |
| `rice.seeraga_samba` | raw | jeera samba, seeraga samba | — | Tamil: சீரக சம்பா (seeraga samba) | **Related to** jeerakasala. Substituting basmati changes the variant, so the recipe must mark that substitute as “different” |

### 6.2 Whole spices

| Canonical id | Forms | English aliases | Hindi | Comparison notes |
| --- | --- | --- | --- | --- |
| `spice.cardamom_green` | whole pod, seeds, ground | green cardamom, elaichi | हरी इलायची (hari elaichi), छोटी इलायची (chhoti elaichi) | **Different** from black cardamom (another plant) |
| `spice.cardamom_black` | whole pod | black cardamom | बड़ी इलायची (badi elaichi) | **Different** from green cardamom |
| `spice.clove` | whole, ground | clove | लौंग (laung) |  |
| `spice.cinnamon` | stick, ground | cinnamon, true cinnamon | दालचीनी (dalchini) | **Related to** cassia. In India “dalchini” usually means cassia, so the alias needs a note, not a silent mapping |
| `spice.cassia` | bark, ground | cassia | दालचीनी (dalchini, ambiguous) | Related to cinnamon |
| `spice.bay_leaf_indian` | dried leaf | Indian bay leaf, tej patta | तेजपत्ता (tejpatta) | **Different** from bay laurel; translating “tej patta” as “bay leaf” is a common error |
| `spice.shahi_jeera` | whole seed | black cumin, caraway-like cumin | शाही जीरा (shahi jeera), काला जीरा (kala jeera) | **Different** from nigella (kalonji), which is also sold as “black cumin”. Never map the English alias without the botanical note |
| `spice.cumin` | whole, ground | cumin | जीरा (jeera) |  |
| `spice.fennel` | whole, ground | fennel seed | सौंफ (saunf) |  |
| `spice.coriander_seed` | whole, ground | coriander seed | धनिया (dhaniya) | Same Hindi word as the fresh leaf: the form decides which is meant |
| `spice.mace` | blade, ground | mace | जावित्री (javitri) | Related to nutmeg (same fruit) |
| `spice.nutmeg` | whole, ground | nutmeg | जायफल (jaiphal) | Related to mace |
| `spice.black_pepper` | whole, ground | black peppercorns | काली मिर्च (kali mirch) | Related to white pepper |
| `spice.saffron` | threads, powder | saffron | केसर (kesar) | Powder may be adulterated; recipes specify threads |
| `chilli.dried_red` | whole, powder, paste (state) | dried red chilli | साबुत लाल मिर्च (sabut lal mirch) | Kashmiri chilli is a **related** cultivar, milder; recipes must say which |

### 6.3 Spice blends and aromatic waters

| Canonical id | Type | Allergen status | Note |
| --- | --- | --- | --- |
| `blend.garam_masala` | composite, no fixed recipe | **Unknown** unless the brand or house recipe is declared | Model as composite. A Dishverse house blend may later be declared with its parts, which would remove the unknown status |
| `blend.biryani_masala` | composite | Unknown | Not used in the drafts; listed because many cooks use it |
| `bundle.potli` | a set of whole spices tied in cloth | Derived from its listed parts | Modelled as a group of ordinary ingredients, not a composite product |
| `aromatic.kewra_water` | single-ingredient distillate | No major allergens known; confirm per product | केवड़ा जल (kewda jal) |
| `aromatic.rose_water` | single-ingredient distillate | As above | गुलाब जल (gulab jal) |
| `aromatic.mitha_attar` | composite perfume concentrate, food grade | **Unknown** | Composition varies by maker. Always optional in recipes |

### 6.4 Meat

| Canonical id | Forms and cuts | Hindi | Ambiguity to handle |
| --- | --- | --- | --- |
| `meat.goat` | bone-in curry cut, shoulder, leg, ribs | बकरे का मांस (bakre ka maans); colloquially मटन (mutton) | **“Mutton” means goat in India and sheep in the UK and elsewhere.** Store the canonical animal; show “mutton” only as a regional alias with a note |
| `meat.lamb` | curry cut, leg, shoulder | भेड़ का मांस (bhed ka maans) | Related to goat in recipes, not exact |
| `meat.chicken` | bone-in curry cut, boneless thigh | चिकन, मुर्ग़ (murgh) |  |
| `meat.beef` | curry cut | Malayalam: ബീഫ് (beef) | Thalassery and Kalyani traditions use it. Kept as a separate recipe, never a silent swap |
| `egg.hen` | whole, hard-boiled (state) | अंडा (anda) | Allergen: egg |

### 6.5 Fats and dairy

| Canonical id | Forms | Hindi | Allergen |
| --- | --- | --- | --- |
| `fat.ghee` | clarified butter | घी (ghee) | Milk. “Vanaspati” is a **different** ingredient (hydrogenated vegetable fat), never an alias |
| `fat.oil_neutral` | sunflower, groundnut, rice bran | तेल (tel) | Groundnut oil carries a peanut flag: the form must be specific when known |
| `fat.coconut_oil` | virgin, refined | नारियल तेल (nariyal tel) | Coconut: allergen status differs by jurisdiction (listed as a tree nut in some US guidance); mark per region |
| `dairy.yoghurt` | plain whole milk, hung (state) | दही (dahi); English in India: curd | “Curd” in Indian English is an **alias** of yoghurt; in British English it can mean cheese curds. Regional alias with note |
| `dairy.milk` | whole | दूध (doodh) | Milk |

### 6.6 Preparation states used

Rinsed, soaked (with time), drained, par-boiled (with doneness), thinly sliced, chopped, crushed, slit, ground, paste, whisked, fried crisp (birista), hard-boiled, halved, pricked, melted, soaked in liquid (saffron).

**Birista** (fried onions) is recorded as a preparation state of `onion`, not as a separate ingredient. A shop-bought packet of fried onions is a **form** (`onion · fried, packaged`) because it may contain other ingredients and has its own allergen status.

### 6.7 Measurement rules

- Rice and meat by **weight** (g, kg), never cups. Cup equivalents may be shown, generated, never stored.
- Whole spices by **count** (pods, cloves, leaves) or length (cinnamon in cm). Ground spices by teaspoon, with an optional gram weight.
- Saffron by **weight** (0.25 g) because “a pinch” ranges from about 20 to 100 threads.
- Ghee in tablespoons for cooking steps; when converting, 1 tbsp of ghee is treated as about 13 g (to be confirmed by weighing in kitchen testing).
- Liquids in ml and l. Drops only for attar.
- Eggs and potatoes by count with an approximate weight, because they are served whole, one per plate.

## 7. Geographic and cultural associations

The Phase 2.4 model separates **places** (with a type and whether they are historical) from **associations** (with a role: origin claim, traditional area, popular in, diaspora). Modern and historical places are separate records linked by historically\_related\_to, so a modern state is never shown as the place where a dish arose centuries before that state existed.

### 7.1 Places

Coordinates are approximate centre points for map pins, for Ambur and Arcot taken from Wikipedia on 22 December 2026; the others are approximate values from general reference knowledge and every one must be checked against a gazetteer before use. Wikidata identifiers are not yet recorded: they must be looked up and checked one by one, not guessed. That lookup is a Phase 2.6 data task.

| Place | Type | Modern or historical | Approx. coordinates | Linked to |
| --- | --- | --- | --- | --- |
| Hyderabad (city) | city | modern | 17.385° N, 78.487° E | contained\_in Telangana |
| Old City, Hyderabad | neighbourhood | modern | 17.362° N, 78.475° E | contained\_in Hyderabad |
| Hyderabad State | princely state | historical (1724 to 1948) | area, no pin | historically\_related\_to Telangana, and to parts of Maharashtra and Karnataka |
| Lucknow | city | modern | 26.847° N, 80.946° E | contained\_in Uttar Pradesh |
| Awadh | historical region and kingdom | historical | area, no pin | overlaps Uttar Pradesh; historically\_related\_to Lucknow |
| Kolkata | city | modern | 22.573° N, 88.364° E | contained\_in West Bengal |
| Metiabruz | neighbourhood | modern, with historical significance | 22.54° N, 88.27° E (to be checked) | contained\_in Kolkata metropolitan area |
| Bengal | historical region | historical | area | overlaps West Bengal (India) and Bangladesh |
| Thalassery | town | modern | 11.748° N, 75.489° E | contained\_in Kannur district, Kerala |
| Malabar | historical region | historical | area | overlaps several north Kerala districts |
| Ambur | town | modern | 12.780° N, 78.718° E | contained\_in Tirupattur district, Tamil Nadu |
| Vaniyambadi | town | modern | 12.68° N, 78.62° E (to be checked) | contained\_in Tirupattur district |
| Arcot | town | modern | 12.905° N, 79.324° E | contained\_in Ranipet district |
| Carnatic (Nawabs of Arcot) | historical polity | historical | area | historically\_related\_to Arcot and Ambur |
| Kutch | district and historical region | both | 23.24° N, 69.67° E (Bhuj, the main town) | contained\_in Gujarat |
| Kathiawar | historical region (peninsula) | historical | area | overlaps Saurashtra, Gujarat |
| Sindh | province and historical region | both | area | contained\_in Pakistan (modern) |
| Karachi | city | modern | 24.861° N, 67.001° E | contained\_in Sindh |

**A boundary change to record.** Tamil Nadu Tourism places Ambur in Vellore district (S13). Ambur now lies in Tirupattur district, created from Vellore in 2019, and Arcot in Ranipet district (S14). The tourism text is out of date, not wrong about the dish. Dishverse should link Ambur to the current district and keep “formerly Vellore district” as a dated note.

### 7.2 Associations

| Variant | Place or community | Role | Status |
| --- | --- | --- | --- |
| Hyderabadi | Hyderabad State, Asaf Jahi court | origin\_claim | Widely held |
| Hyderabadi | Hyderabad city | traditional\_area | Established |
| Lucknowi | Awadh, Nawabi court | origin\_claim | Widely held |
| Lucknowi | Lucknow | traditional\_area | Established |
| Kolkata | Metiabruz, exiled Awadh court | origin\_claim | Widely held (the exile itself is established) |
| Kolkata | Kolkata and West Bengal | popular\_in | Established |
| Kolkata | Dhaka and Bangladesh | popular\_in | Contested: some Bangladeshi sources use the potato tradition (S45); needs its own check |
| Thalassery | Thalassery; Mappila community of Malabar | origin\_claim, traditional\_area | Widely held |
| Thalassery | Kutchi Memon traders | influenced\_by | Single source (S09): record as a claim, not a fact |
| Ambur | Carnatic, Nawabs of Arcot | origin\_claim | Widely held |
| Ambur | Ambur and Vaniyambadi | traditional\_area | Established |
| Memoni | Memon community | community association | Established |
| Memoni | Sindh | origin\_claim | Contested |
| Memoni | Kutch, Kathiawar and Gujarat | origin\_claim | Contested |
| Memoni | Karachi | diaspora, popular\_in | Widely held |

A community is not a place. Mappila and Memon are recorded as **communities** with their own association records, so a reader can see “associated with the Memon community” without the page implying that every Memon family cooks it the same way, or that only Memons cook it.

## 8. Photography shortlist

Candidates come from Wikimedia Commons, searched on 22 December 2026 through the Commons search API. The licence, creator and date below are what the file metadata reported. **Nothing has been downloaded, edited or uploaded.** These are candidates for review only.

Rules that apply to every row:

- These are **documentary photos of the variant as served somewhere**, never photos of Dishverse’s recipe. A caption must never suggest the pictured plate was made from a Dishverse recipe.
- CC BY and CC BY-SA allow commercial use with attribution. **CC BY-SA** also requires that an edited version (cropped, recoloured) is shared under the same licence. Keep edits minimal and record them.
- Before use, open each file page and confirm: the licence is still the same; the uploader is plausibly the creator (“own work”); no person is identifiable; no restaurant brand or logo is prominent.
- No stock images, and no AI-generated images, are on this list.

| Variant | File (Commons) | Creator | Licence | Taken | Fit | Flags |
| --- | --- | --- | --- | --- | --- | --- |
| Hyderabadi | “Hyderabadi Dum Biryani”.jpg | Mahi Tatavarty | CC BY-SA 4.0 | Apr 2021 | Good | None found yet |
| Hyderabadi | Hyderabadi egg biryani.jpg | Ravi Dwivedi | CC BY-SA 4.0 | not stated | Shows sides (mirchi ka salan, raita) | Egg version; label it as such |
| Hyderabadi | Chicken Hyderabadi Biryani.JPG | Dheerajk88 | CC BY-SA 4.0 | Sep 2014 | Fair | Wiki Loves Food 2015 entry |
| Hyderabadi | Hyderabadi Biryani 2.jpg | User “Hyderabadi biryani” | CC BY-SA 3.0 | not stated | Unclear | **Uploader name matches the subject; authorship doubtful. Exclude unless confirmed** |
| Lucknowi | Awadhi mutton biryani.jpg | Faizhaider (English Wikipedia) | CC BY-SA 3.0 | not stated | Good | Transferred from English Wikipedia; check the original upload log |
| Lucknowi | Mutton Biryani at Idris.JPG | Pranaykuma12 | CC BY-SA 4.0 | 2015 | Good, documentary | Names a restaurant; caption must not read as an endorsement |
| Lucknowi | Lucknowi chicken Dam Biryani.jpg | AnshXAmolik | CC BY-SA 4.0 | not stated | Fair | Promotional description text |
| Kolkata | Kolkata mutton biryani.jpg | DeepanjanGhosh | CC BY-SA 4.0 | Feb 2020 | **Best candidate**: shows meat, egg and potato | None found yet |
| Kolkata | Kolkata Mutton Biryani.jpg | Sumit Surai | CC BY-SA 4.0 | Jun 2016 | Good |  |
| Kolkata | Biryani - Kolkata 2012-03-07 9242.JPG | Biswarup Ganguly | CC BY-SA 3.0 | Mar 2012 | Documentary (foil takeaway box) | Useful for a “street” context image |
| Thalassery | Thalassery biriyani in dining table.jpg | Maureen | CC BY 2.0 | Jun 2013 | Good | Likely imported from Flickr; verify Flickr licence review |
| Thalassery | Thalassery biryani -1.jpg | Sheetal | CC BY 2.5 | 2008 | Fair | Description says it is Kerala’s “sole” biryani: do not reuse that text |
| Thalassery | Prepared Thalassery Biriyani.jpg | Samira Khan | CC BY 2.0 | 2005 | Fair | Old, low resolution likely |
| Ambur | Ambur Briyani.jpg | Antonyjp2001 | CC BY-SA 4.0 | Feb 2015 | Good | Chicken version |
| Ambur | Ambur Mutton Briyani.jpg | Sreenorainee | CC BY-SA 4.0 | May 2021 | Good |  |
| Ambur | Chicken biriyani @ Star Ambur Biriyani (7519153014).jpg | ShashiBellamkonda | CC BY 2.0 | not stated | Exclude | **Shot at a branded restaurant in the USA; brand in the title** |
| Memoni | none found | — | — | — | — | No Commons file matched. Ask the community reviewer for a photo under a clear licence, or commission one later |

**Attribution format to use** (example): Photo: DeepanjanGhosh, Wikimedia Commons, CC BY-SA 4.0, with links to the file page and the licence, plus “cropped” if edited.

## 9. Source and claim registry

### 9.1 Conventions

- **Retrieved:** every source was located on 21 or 22 December 2026. **Most were read through search-engine extracts, not full page reads.** Before any claim is published, each source behind it must be opened in full and the claim confirmed there. This is listed as a blocker in section 14.3.
- **Licence and use:** unless stated, a source is all rights reserved. Dishverse may **cite facts and describe them in its own words**; it may not copy text, recipes or photos. Wikipedia and Wikibooks text is CC BY-SA 4.0; Dishverse still only cites it.
- **Credibility:** A = official, academic or primary community voice; B = established news or editorial publication; C = encyclopaedia, wiki or tertiary summary; D = blog, brand site, commercial recipe site or AI-assisted article. C and D sources never count alone.
- **URL status:** every source now has a URL, or is marked replaced or dropped (section 9.6). S22 is available only through a paywalled copy and counts as unread until opened.

### 9.2 Sources

| ID | Title or subject | Publisher or author | URL | Published | Type | Cred. |
| --- | --- | --- | --- | --- | --- | --- |
| S01 | Biryani | Wikipedia | en.wikipedia.org/wiki/Biryani | living page | Encyclopaedia | C |
| S02 | Hyderabadi biryani | Wikipedia | en.wikipedia.org/wiki/Hyderabadi\_biryani | living page | Encyclopaedia | C |
| S03 | For the love of biryani | Diaspora Co. journal | diasporaco.com/blogs/journal/for-the-love-of-biryani | not stated | Brand blog | D |
| S04 | Hyderabadi biryani: tracing the origins | Siasat Daily | siasat.com/hyderabadi-biryani-tracing-the-origins-of-indias-iconic-dish-3234223/ | not stated | Regional news | B |
| S05 | Hyderabadi cuisine | Wikipedia | en.wikipedia.org/wiki/Hyderabadi\_cuisine | living page | Encyclopaedia | C |
| S06 | Hyderabadi biryani recipe and history | OneIndia | oneindia.com (article 8008957) | not stated | AI-generated summary, per the page | D |
| S07 | Thalassery cuisine | Wikipedia | en.wikipedia.org/wiki/Thalassery\_cuisine | living page | Encyclopaedia | C |
| S08 | Mappila cuisine: biriyani | Kerala Tourism (Govt of Kerala) | keralatourism.org/islam-in-kerala/mappila-cuisine/biriyani | not stated | Official | A |
| S09 | The Spice Route (What’s it about Thalassery biryani) | Open Magazine, Amita Shah | openthemagazine.com/cover-stories/new-year-2019-issue/the-spice-route | 19 Dec 2018 | Magazine feature | B |
| S10 | Memoni biryani: how the dish became a legacy of Gujarat | Slurrp | slurrp.com/article/memoni-biryani-sindh-to-india-how-the-dish-became-a-legacy-of-gujarat-1709278392739 | not stated | Food site | D |
| S11 | Cookbook: Thalassery Biryani (cites Ummi Abdulla) | Wikibooks | en.wikibooks.org/wiki/Cookbook:Thalassery\_Biryani | living page | Wiki cookbook | C |
| S12 | Thalassery biryani; best-rated biryani varieties | TasteAtlas | tasteatlas.com/thalassery-biryani; tasteatlas.com/best-rated-biryani-varieties-in-the-world | not stated | Food database (read only, not scraped) | C |
| S13 | Biriyanis of Tamil Nadu | Tamil Nadu Tourism (Govt of Tamil Nadu) | tamilnadutourism.tn.gov.in/food/biriyanis-of-tamil-nadu | not stated | Official | A |
| S14 | Arcot biryani | Ranipet district, NIC | ranipet.nic.in/?p=29236 | not stated | Official | A |
| S15 | Replaced by S50 (original Deccan Herald article not found) | — | — | — | — | — |
| S16 | The unheard tale of Tamil Nadu’s Ambur biryani | Zee Zest | zeezest.com/food/what-is-ambur-biryani-ambur-biryani-recipe-zee-zest-273 | not stated | Lifestyle site | D |
| S17 | A beginner’s guide to biryani | Saveur | saveur.com/south-asian-indian-biryani-guide | not stated | Food magazine | B |
| S18 | Biryani stories: in search of the origin of biryani | Global Voices | globalvoices.org/2019/02/16/biryani-stories-in-search-of-the-origin-of-biryani/ | 16 Feb 2019 | Citizen media | B |
| S19 | Biryani in Pakistan (Memoni section) | Google Arts & Culture, SOCH Outreach Foundation | artsandculture.google.com/story/GAXB5D1onyiWJw | 2020 | Cultural institution | A |
| S20 | Cutchi Memoni biryani | The Asian Age (PressReader copy) | pressreader.com/india/the-asian-age/20180916/283991833187522 | 16 Sep 2018 | News, quotes a community cook | B |
| S21 | In the homes of Pakistan’s Memons, age-old recipes bring nostalgia | Arab News | arabnews.com/node/2284081 | 10 Apr 2023 | News, quotes community members | B |
| S22 | The Memon kitchen’s diverse Ramzan menu | Mint (paywalled Magzter copy; livemint original not found) | magzter.com/stories/newspaper/Mint-Bangalore/THE-MEMON-KITCHENS-DIVERSE-RAMZAN-MENU | 29 Mar 2025 | News | B, unread |
| S23 | Hyderabadi Dum Biryani | Telangana360 | telangana360.com/2026/05/hyderabad-biryani.html | May 2026 | Regional site | C |
| S24 | The story of biryani (cites Collingham, Sadaf Hussain) | Gulf News | gulfnews.com (article 1.1712231821941) | not stated | News | B |
| S25 | Delicate flavours of Awadh | National Virtual Library of India (Govt of India) | nvli.in/stories/delicate-flavours-awadh | not stated | Official cultural archive | A |
| S26 | Difference between pulao, biryani and tahri | Chef Kunal Kapur | chefkunalkapur.com/?p=3808 | not stated | Chef blog | D |
| S27 | Journey of biryani | Deccan Herald | deccanherald.com/content/576023/journey-biryani.html | not stated | News | B |
| S28 | Replaced by S55 and S65 (original Times Life article not found) | — | — | — | — | — |
| S29 | The story of biryani, with recipe | Dawn | dawn.com/news/1511760 | Apr 2020 | News (Pakistan) | B |
| S30 | Shades of the humble biryani | Deccan Herald | deccanherald.com/metrolife/shades-humble-biryani-702238.html | not stated | News quoting historians | B |
| S31 | Biryani / Pulao (Lucknow vendors) | Google Arts & Culture, Lucknow Bioscope | artsandculture.google.com/story/gQVxtdlHkOrGrw | 2022 | Cultural institution, oral accounts | A |
| S32 | Biryani and Kolkata | Vir Sanghvi | virsanghvi.com/Article-Details.aspx?Key=1777 | not stated | Critic’s column (cites Kanjilal, Pritha Sen) | B |
| S33 | Oudh’s nahaari | The Quint | thequint.com (nahaari feature) | not stated | News | B |
| S34 | Veg pulao vs vegetarian biryani | Onmanorama | onmanorama.com/food/features/2023/12/10/veg-pulao-vegetarian-biryani-difference.html | Dec 2023 | News | B |
| S35 | Which is the world’s best biryani? | Gulf News | gulfnews.com (article 1.2217020) | not stated | Opinion | B |
| S36 | Why Lucknow dishes still taste of royalty | South China Morning Post | scmp.com (article 2145173) | not stated | Travel feature | B |
| S37 | The Kolkata biryani: culture, identity and politics | Sahapedia | sahapedia.org/the-kolkata-biryani-culture-identity-and-politics | not stated | Cultural encyclopaedia | A |
| S38 | Who put the potato in the Kolkata biryani? | Live History India | livehistoryindia.com/story/living-culture/who-put-the-potato-in-the-kolkata-biryani | not stated | History site | B |
| S39 | Wajid Ali Shah and the Kolkata biryani | The Statesman | thestatesman.com (article 1503311544) | not stated | News supplement | B |
| S40 | Manzilat Fatima keeps family history alive | The Better India | thebetterindia.com/323582/ | not stated | Interview with a descendant | B |
| S41 | The potato in Kolkata biryani has a story | The Better India | thebetterindia.com (article 11859889) | 2026 | News | B |
| S42 | Kolkata biryani | Wikipedia | en.wikipedia.org/wiki/Kolkata\_biryani | living page | Encyclopaedia | C |
| S43 | Awadhi cuisine | Wikipedia | en.wikipedia.org/wiki/Awadhi\_cuisine | living page | Encyclopaedia | C |
| S44 | Cookbook: Hyderabad Biryani | Wikibooks | en.wikibooks.org/wiki/Cookbook:Hyderabad\_Biryani | living page | Wiki cookbook | C |
| S45 | What makes biryani so aloo-ring? | The Business Standard (Bangladesh) | tbsnews.net/node/1022796 | not stated | News | B |
| S46 | Ambur; Arcot | Wikipedia | en.wikipedia.org/wiki/Ambur; en.wikipedia.org/wiki/Arcot | living pages | Encyclopaedia (coordinates only) | C |
| S47 | Dropped: Veg Recipes of India (usage evidence only; S51 covers the same point) | — | — | — | — | — |
| S48 | Kolkata-style biryani to a 96-year-old recipe | Gulf News | gulfnews.com (article 1.500074454) | not stated | News | B |
| S49 | Malabar Muslim Cookery, Ummi Abdulla | Orient Longman, 1981; later Orient Blackswan editions | print | 1981 | Community cookbook | A, **not consulted** |
| S50 | Ambur biryani has become a brand of its own | DT Next | dtnext.in/news/tamilnadu/ambur-biryani-has-become-a-brand-of-its-own | 13 Jun 2022 | Regional news, quotes an Ambur restaurant owner | B |
| S51 | These 5 restaurants in Thalassery serve the best biryani | Outlook Traveller | outlooktraveller.com/experiences/food-and-drink/these-5-restaurants-in-thalassery-kerala-serve-the-best-biryani | not stated | Travel magazine | B |
| S52 | Malabar cuisine: Kozhikode and Thalassery food trails | Onmanorama | onmanorama.com/food/features/2022/05/22/malabar-cuisine-kozhikode-thalassery-food-trails.html | 22 May 2022 | News | B |
| S53 | Why Kerala’s Thalassery biryani in Dubai is addictive | Gulf News, Manjusha Radhakrishnan | gulfnews.com (article 1.500297531) | not stated | News | B |
| S54 | Paris Hotel Street, Thalassery heritage circuit | Kerala Tourism (Govt of Kerala) | keralatourism.org/thalassery/tourist-circuits/harbour-town/paris-hotel-street | not stated | Official | A |
| S55 | The making of biryani (quotes historian Mohsina Mukadam) | Live History India | livehistoryindia.com/story/living-culture/the-making-of-biryani | not stated | History site | B |
| S56 | A culinary journey through India’s biryani trail | Asia Media Centre (NZ) | asiamediacentre.org.nz/features/a-culinary-journey-through-indias-biryani-trail | not stated | Feature | B |
| S57 | Biryani types (Ambur, Memoni, Lucknavi) | Dawn | dawn.com/news/1302729 | not stated | News (Pakistan) | B |
| S58 | Rice, fat, meat, streets | Fifty Two, Ahmer Naqvi | fiftytwo.in/story/rice-fat-meat-streets | not stated | Long-form reporting | B |
| S59 | From Sindhi pulao to Memon khausey | Arab News | arabnews.pk/node/2118366/pakistan | 11 Jul 2022 | News, quotes community members | B |
| S60 | Biryani: simple home style (Memon recipe) | Memon.com community site | memon.com/recipes/d0b3b2ae-b494-418c-afcc-4a9b9f6baf7a | not stated | Community portal, authority unknown | C |
| S61 | Tamil Nadu’s biryani love: Ambur, Thalapakatti and others | The News Minute | thenewsminute.com (feature 64877) | not stated | News | B |
| S62 | Kerala’s culinary capital Kozhikode beckons | Deccan Herald | deccanherald.com/features/kerala-s-culinary-capital-kozhikode-beckons-1234439.html | not stated | Travel feature | B |
| S64 | History of biryani in India | The Better India | thebetterindia.com/60553/history-biryani-india/ | 2016 | News | B |
| S65 | Biryani originated in India, not the Middle East | International Business Times India | ibtimes.co.in (article 848523) | not stated | News | D |

### 9.3 Independence: what counts once

Repeats of one original claim are not independent. The groups below were found during research.

| Claim | Sources that repeat it | Counted as |
| --- | --- | --- |
| Wajid Ali Shah was exiled to Metiabruz in 1856 | S27, S37, S38, S39, S40, S41, S45 | Established historical fact (not a food claim; independence not needed) |
| The potato was added to save money | S48, S32 (citing Pritha Sen), Swiggy recipe page | **Two** voices: the restaurateur in S48, and Pritha Sen |
| The potato was a deliberate innovation | S37 and S40 (both quote Manzilat Fatima) | **One** voice |
| Thalassery biryani uses kaima rice | S07, S08, S09 | Three, but S07 may draw on S08: counted as **two** |
| Hyderabadi kacchi method | S02, S44, S27, S23, S35 | S02 and S44 are both community wikis that may share a source: counted as **four** |
| Ambur recipe attributed to a Baig | S13, S16 | **Two**, disagreeing on the first name |
| Mumtaz Mahal story | S03, S29 and many others | Zero: all repeat one legend with no original source |
| Thalassery and Ummi Abdulla’s book | S11 citing S49 | **One**, until the book is consulted |

### 9.4 Contradictions logged

| Topic | Side A | Side B | Handling |
| --- | --- | --- | --- |
| Potato in Kolkata biryani | Economy measure (S48, S32) | Innovation (S37, S40); the economy story may be wrong (S41) | Present both on the page |
| Ambur rice | Seeraga samba only (S13, S14) | Basmati also used (S16) | Seeraga samba as typical; basmati as a known alternative, marked “different” |
| Ambur cook’s name | Hussain Baig (S13) | Hasin Baig (S16) | Use neither name on the page until resolved |
| Memoni spice level | Strong spicing (S29) | Minimal spice (S20) | Hold for community review |
| Memoni origin | Sindh (S17) | Kutch and Gujarat (S19, S21) | Present as contested; S22 may reconcile |
| Biryani reached India with the Mughals | Yes (S01 citing Collingham) | No, it came earlier from Persia (S01 citing Pant); or it is Indian (S28) | Present the mainstream view first, then the disputes |
| Lucknow’s dish | Dum pukht biryani (S33, S36) | Really yakhni pulao (S31, S32) | Naming note on the page |
| Ambur’s district | Vellore (S13) | Tirupattur (S46) | Boundary change after 2019; use Tirupattur |

### 9.5 Claims that may not be published

A claim may be published only when it is **Verified** in section 9.7 and its sources have been read in full. Single-source, disputed and unsupported claims stay in the registry and may appear on a page only as what they are: “one source says”, “sources disagree”, or “a popular story with no evidence”. S63 is unused: it was merged into S12.

### 9.6 Resolution of the 14 missing references

The first version said 13 sources lacked a URL. The correct count was 14 (S09, S10, S11, S12, S15, S16, S17, S18, S19, S20, S21, S22, S28, S47).

| ID | Outcome | Note |
| --- | --- | --- |
| S09 | Recovered | Author and date now recorded |
| S10 | Recovered | Still a D source; supports nothing alone |
| S11 | Recovered | Cites Ummi Abdulla; counts with S49, not separately |
| S12 | Recovered | TasteAtlas lists Malabar biryani and Thalassery biryani as separate entries |
| S15 | Replaced by S50 | The Deccan Herald Ambur article could not be found |
| S16 | Recovered | A Slurrp article repeats its Hasin Baig account and is not counted |
| S17 | Recovered |  |
| S18 | Recovered |  |
| S19 | Recovered |  |
| S20 | Recovered | PressReader copy of the print article |
| S21 | Recovered | About Memon cooking generally, not biryani specifically |
| S22 | Recovered, unread | Paywalled copy only |
| S28 | Replaced by S55 and S65 | The Times Life article could not be found |
| S47 | Dropped | It only showed loose naming, which S51 also shows |

Result: 11 recovered, 2 replaced, 1 dropped.

### 9.7 Claim-level source matrix

**Verified** = at least two independent sources, one rated A or B, repeats counted once. **Single-source** = one independent source. **Disputed** = credible sources disagree. **Unsupported** = no evidence beyond repetition of a story.

| # | Claim | Status | Independent sources counted |
| --- | --- | --- | --- |
| C1 | The name comes from Persian words for rice and for frying or roasting | Verified | S34, S01, S55 |
| C2 | Modern biryani took shape in Mughal court kitchens (as an interpretation) | Verified | S01 (Collingham), S24, S18 |
| C3 | Biryani existed in India, or in Persia, before the Mughals | Disputed | S01 (Pant), S55, S65 against C2 |
| C4 | Mumtaz Mahal invented biryani | Unsupported | S03, S29 repeat one legend |
| C5 | Timur brought biryani to India | Unsupported | S27 repeats it; S55 calls it incorrect |
| C6 | Biryani is layered and pulao is not | Disputed | S30 (Karan) against S02 |
| C7 | “Tehri” names two different dishes (Awadhi veg; Hyderabadi tahari) | Verified | S26, S05, S06 (S06 not counted) |
| C8 | Hyderabadi biryani has kacchi and pakki styles | Verified | S02, S27, S44, S23 |
| C9 | Hyderabadi kacchi: raw marinated meat under par-cooked basmati, dough-sealed | Verified | S23, S35, S04 |
| C10 | Hyderabadi biryani was created by the first Nizam’s cook | Unsupported | Folklore reported in S02 |
| C11 | Hyderabadi biryani is served with mirchi ka salan | Verified | S23, S44 |
| C12 | Lucknowi biryani is pakki, with meat and rice cooked separately | Verified | S25, S64, S57 |
| C13 | Lucknowi biryani is mildly spiced | Verified | S43, S64, S57 |
| C14 | Lucknow’s dish is really yakhni pulao | Disputed | S31, S32 against S33 |
| C15 | Wajid Ali Shah was exiled to Metiabruz in 1856 | Verified (historical fact) | S37, S38, S27 |
| C16 | Kolkata biryani includes potato and egg | Verified | S37, S42, S18 |
| C17 | Kolkata biryani is milder than most | Verified | S18, S40, S45 |
| C18 | The potato was added to save money | Disputed | S48, S32 (Sen) against S37/S40 (one voice), S41 |
| C19 | Kolkata biryani uses mitha attar | Single-source | Retail recipe page only |
| C20 | Thalassery biryani uses kaima or jeerakasala rice, not basmati | Verified | S08, S09, S11/S49, S51 |
| C21 | Thalassery biryani is pakki (rice and masala cooked separately) | Verified | S11/S49, S51 |
| C22 | Charcoal is placed on the lid | Single-source | S09 |
| C23 | Kutchi Memon traders popularised biryani in Thalassery | Single-source | S09 (Karassery) |
| C24 | The dish’s story began at Paris Restaurant in 1942 | Single-source | S54 |
| C25 | Cashews and raisins are typical | Disputed | S51, S52 against S53 |
| C26 | Fennel is typical | Single-source | S51 |
| C27 | Thalassery biryani is Kerala’s only biryani | Disputed | S07 against S62, S53 (Kozhikodan biryani) |
| C28 | Ambur biryani uses seeraga samba rice | Verified | S13, S14, S64 |
| C29 | Ambur meat and rice cook together in one pot | Single-source | S14 |
| C30 | Ambur biryani is linked to the Nawabs of Arcot | Verified | S13, S16, S61 |
| C31 | A cook named Baig, from the Nawab’s kitchen, is credited | Verified that a Baig is credited; first name disputed | S13 (Hussain), S16 (Hasin), S56 (Hussain) |
| C32 | A dried red chilli paste is the base | Single-source | S13 |
| C33 | Ambur biryani is mild | Disputed | S13 against S57 |
| C34 | The Memon community came from Sindh and settled in Kutch and Kathiawar from the 15th century | Verified | S22 (unread), S21, S17 |
| C35 | Memon cooks use the name “Memoni biryani” | Single-source | S20 (S58 shows trade use) |
| C36 | The commercial Memoni masala derives from Bantva Memon akhni pulao | Single-source | S58 |
| C37 | Memoni biryani uses potato, yoghurt and fried onion | Verified | S18, S20 |
| C38 | Memoni biryani is very spicy | Disputed | S29, S57, S19, S64 against S20 |

Totals: 18 verified (one with a disputed detail), 9 single-source, 8 disputed, 3 unsupported. Verified still means “enough evidence on paper”: every source must be read in full before publication (section 9.1).

## 10. Validation report

The Phase 2.5 records were checked by hand against the 22 validation rules from Phase 2.4 and the licensing rules from Phase 2.3. Two columns matter, as approved: what blocks **saving a draft**, and what blocks **publishing or raising status**. No rule blocked saving any record. The results below are about publishing.

### 10.1 Taxonomy and data rules

| Check | Result | Records affected |
| --- | --- | --- |
| Every variant is linked to exactly one dish (biryani) | Pass | All six |
| Every variant passed the four-part test, or is marked provisional | Pass | Memoni marked provisional |
| Umbrella words resolved by evidence, not assumed | Pass | Malabar, Arcot, tehri, “mutton”, “curd”, “dalchini”, “black cumin” |
| No pilaf ancestry claim; neutral rice grouping used | Pass | Biryani, pulao, tehri |
| Relationships carry a status and sources | Pass | Every relationship in sections 2, 3 and 7 |
| Geography uses contained\_in, overlaps and historically\_related\_to correctly | Pass, with one fix | Ambur district corrected (section 7.1) |
| Every recipe ingredient maps to a canonical ingredient and form | Pass | 6 recipes, about 45 distinct canonical ingredients (counted by hand) |
| Allergen status set to contains, does not contain or unknown for each recipe | Pass | Unknown used for garam masala and mitha attar |
| No allergen-free claim inferred | Pass | No recipe says “free from” anything |
| Optional ingredients labelled | Pass | Mitha attar |
| Recipe times add up (active, cooking, resting, total) | Pass with a note | Lucknowi total assumes the marinade overlaps onion frying |
| Each recipe is a version 1, immutable once saved | Not yet applicable | No records stored; drafts live in this document |
| Status calculated, never set by hand | Pass | 2 candidates for Source verified, 4 Draft; none holds Source verified |
| Cultural review recorded separately from verification status | Pass | All six: not reviewed |
| No recipe claims kitchen testing | Pass |  |

### 10.2 Source and licensing rules

| Check | Result | Note |
| --- | --- | --- |
| Three sources preferred, never fewer than two, per published claim | **Fail for some claims** | Single-source, disputed and unsupported claims are listed in section 9.7 and cannot be published as fact |
| Repeats counted once | Pass | Section 9.3 |
| Every source has publisher, URL, date and retrieval date | **Resolved on remediation** | All 14 missing references resolved (section 9.6); most sources still need a full read before publication |
| No copied text, recipe or photo | Pass | Recipes are original; no source text reused beyond short quoted terms |
| Non-commercial, research-only or unverified material kept out of production | Pass | Nothing enters production in this phase |
| Photos commercially compatible and attributed | Pass for the shortlist as listed | Each file page still needs a manual check (section 8) |
| No stock or AI image presented as a recipe photo | Pass | None used |
| Restricted datasets avoided | Pass | No dataset used; TasteAtlas consulted as a reader, not scraped |

### 10.3 Weak points found by validation

- **Thalassery’s variant test** now rests on S08, S09, S11 and S51, which are independent of each other. Ummi Abdulla’s book (S49) has still not been consulted directly.
- **Memoni** is held by its unresolved community recognition (section 3.4), not by missing sources.
- **Wikipedia-heavy claims** (coordinates, the Bahadur Shah Zafar recipe date) need their primary citations before publication.
- **Allergens** were judged from ingredient names only, not product labels. Packaged forms need a product-level check before publication.

## 11. Actual effort and revised estimates

### 11.1 What was actually spent

| Item | Measured or actual | Estimated | Note |
| --- | --- | --- | --- |
| Money spent | **₹0 (actual)** | — | Nothing purchased; no accounts created |
| Research and writing time | **Not measured** | About 3.5 to 5 hours of session time across three sittings on 22 December 2026, including remediation | No start or end times were logged. Reconstructed after the fact, so it is an estimate |
| Web searches and page reads | **About 30 searches and 3 Commons metadata queries (counted from the session)** | — | A count of actions, not a measure of time |
| Amisha’s time | **Not measured** | — | Review time still to come |
| Future kitchen tests | — | **₹7,200 and 20 hours (estimate)** | Nothing spent yet |

Session time is a poor guide to the time a person would need for the same work. The estimates below are for a person doing the work, using this phase as the sample.

### 11.2 Revised unit estimates

| Unit | Phase 2.3 estimate | Revised | Why |
| --- | --- | --- | --- |
| Dish page, dish with contested origins | 4 h | **6 h** | Biryani needed etymology, four claim statuses and a pulao and tehri analysis |
| Dish page, simple dish | 4 h | 4 h | No evidence to change it |
| Variant page | 1.5 h | **2.5 h** | Finding three independent sources and checking independence took longer than planned |
| Recipe draft | 5 h | **6 h** | Added time for writing from characteristics only, tying claims to sources, and allergen status |
| Arranging cultural review | 0.5 h per variant | **1 h per variant** | No reviewer could be identified from desk research; finding one is real work |
| Photo sourcing (Commons screening) | 0.5 h per dish | **1 h per dish** | Each file needs a licence, authorship and branding check |
| Kitchen test | 2.5 h + ₹900 (biryani) | unchanged | Not yet tested; keep until real data exists |

### 11.3 Effect on biryani (all figures estimated, none measured)

|  | Phase 2.3 units | Revised units |
| --- | --- | --- |
| Dish page | 4 h | 6 h |
| 6 variant pages | 9 h | 15 h |
| 6 recipe drafts | 30 h | 36 h |
| Cultural review arranging | 3 h | 6 h |
| Photo sourcing | 0.5 h | 1 h |
| **Research and writing total** | **46.5 h** | **64 h (+38%)** |
| Kitchen tests, 6 recipes | 15 h + ₹5,400 | 15 h + ₹5,400 |
| Allowance for 2 retests (kacchi and Ambur are timing-sensitive) | — | 5 h + ₹1,800 |
| **Total with testing** | **61.5 h + ₹5,400** | **84 h + ₹7,200** |

### 11.4 Effect on the initial 10-dish collection

Biryani is the most complex dish in the collection, so its overrun should not be applied to every dish. A reasonable revision is **+35% for dishes with contested origins and several variants** and **+15% for the others**, until more dishes provide data. The master spec’s totals should be recalculated on that basis after Phase 2.5 is approved. They have not been changed yet.

### 11.5 INDB enquiry

The enquiry about the Indian Nutrient Databank’s licence continues in parallel and blocks nothing in this phase, because no nutrition figures appear in the drafts. Emailing the INDB authors still needs Amisha to send the message from her own address; no reply has been recorded.

## 12. Unresolved claims and reviewer requirements

### 12.1 Unresolved claims

| # | Claim | Status after remediation | What would resolve it |
| --- | --- | --- | --- |
| U1 | Did biryani arrive with the Mughals, earlier from Persia, or develop in India? | Disputed (C2, C3) | Collingham’s and Pant’s own books, read in full |
| U2 | Earliest Mughal-era recipe dates from Bahadur Shah Zafar’s time | Single-source, second-hand | Rana Safvi’s original publication |
| U3 | Why potatoes entered Kolkata biryani | Disputed (C18) | Probably never settled; the page shows both accounts |
| U4 | Hussain Baig or Hasin Baig | Narrowed: probably one person, two spellings (C31) | Ambur Star Biryani family or a local history source |
| U5 | Memoni community recognition | Unresolved (section 3.4) | A Memon community reviewer |
| U6 | Memoni spice level | Disputed (C38) | The same reviewer; possibly two styles |
| U7 | Lucknow’s dish: biryani or yakhni pulao | Disputed (C14) | A Lucknow cook or food historian |
| U8 | Kutchi Memon traders popularised biryani in Thalassery | Single-source (C23) | Ummi Abdulla’s book (S49) or another source |
| U9 | Cashews and raisins in Thalassery biryani | **Disputed** (C25), previously single-source | A Mappila reviewer |
| U10 | Ambur: chilli-paste base, one-pot method, heat level | Single-source and disputed (C29, C32, C33) | A cook from Ambur |
| U11 | Missing source URLs | **Resolved** (section 9.6) | — |
| U12 | Sources read only as search extracts | Open | Read each source behind a published claim in full |

### 12.2 Reviewer requirements

No cultural reviewer has been identified or contacted. **Availability: none confirmed for any variant.** Cultural review status for all six variants is therefore **not reviewed**, and it stays separate from the verification status.

| Variant | Reviewer needed | Minimum | Preferred | Cultural review | Kitchen test | Resolves |
| --- | --- | --- | --- | --- | --- | --- |
| Hyderabadi | Someone who cooks or grew up with Hyderabadi biryani | Community member | Hyderabadi food writer or historian | Pending | Pending | — |
| Lucknowi | A Lucknow cook or Awadhi food historian | Community member | Food historian | Pending | Pending | U7 |
| Kolkata | A Kolkata home cook | Community member | Someone who knows the Metiabruz tradition | Pending | Pending | U3 (context only) |
| Thalassery | A Mappila cook from Malabar | Community member | Mappila food writer | Pending | Pending | U8, U9 |
| Ambur | A cook from Ambur or Vaniyambadi | Community member | Local restaurant family | Pending | Pending | U4, U10 |
| Memoni | Memon community members who cook it | Community member | Two reviewers: one Karachi Memon, one Indian Memon | Pending | Pending | U5, U6; blocks publication of the variant |

Published food historians whose work bears on these questions include Pushpesh Pant, Rana Safvi, Pritha Sen, Sadaf Hussain and Colleen Taylor Sen (all cited second-hand in section 2). They are listed as **sources to read**, not as reviewers. None has been contacted, and approaching them would need Amisha’s approval.

**How to find reviewers, without creating accounts:** Amisha’s own network (classmates and faculty from these regions), college food or culture clubs, and family friends. Each reviewer would be asked to read the variant dossier and recipe draft and answer five fixed questions. Any honorarium would be a purchase and needs approval first.

## 13. Conceptual data requirements for Phase 2.6

This section lists what the data model must be able to hold, based on what biryani actually needed. It is written in plain terms on purpose: **no tables, columns, types or migrations are defined here**, and none should be until Phase 2.6 is approved.

### 13.1 New needs found in this phase

1. **Claims as first-class records.** A claim (“potato was added to save money”) must exist on its own, with a status (established, widely held, contested, unsupported), and link to many sources. The dish page shows claims, not loose sentences.
2. **Independence groups.** Several sources can repeat one original claim. The model must group them so the source count is calculated correctly (section 9.3).
3. **Source completeness.** A source without a URL or date can be stored but cannot support a published claim. This is a publishing rule, not a saving rule.
4. **Source credibility grade** (A to D) and a flag for “read as snippet only”.
5. **Variant test results.** Each variant stores the four criteria, each with pass, partial or fail and its sources, plus an overall result (approved, provisional, rejected).
6. **Provisional variants.** Visible to editors, hidden from the public until a condition is met (here, community review).
7. **Broader regional labels.** Malabar and Arcot are not variants and not aliases. They need a way to exist as broader labels that group variants.
8. **Communities** as their own records, separate from places, with associations to dishes and variants.
9. **Places with time.** Historical places (Awadh, Hyderabad State) and modern ones, plus dated notes for boundary changes (Ambur, formerly Vellore district).
10. **Ingredient forms and preparation states** kept apart: aged basmati is a form; par-boiled is a state; birista is a state of onion; packaged fried onion is a form.
11. **Ambiguous aliases.** An alias must carry its language, script, region and an ambiguity note (“mutton”, “dalchini”, “curd”, “black cumin”).
12. **Composite ingredients** (garam masala, attar) with an optional declared composition. Allergen status is unknown until declared.
13. **Per-recipe allergen status** derived from ingredient statuses, with unknown propagating upward.
14. **Recipe time breakdown** with marinating as its own field, and a note when steps overlap.
15. **Scaling limits** per recipe: a safe range and a reason.
16. **Recipe-to-claim links.** A recipe’s Source verified status is calculated from the claims it relies on, excluding optional ingredients.
17. **Owner confirmation.** A step where a person confirms the recorded source links before a calculated status takes effect.
18. **Media candidates** with file URL, creator, licence and version, capture date, retrieval date, flags (branding, people, doubtful authorship) and a rule that a candidate is never shown as a recipe photo.
19. **Effort logging** per task (start, end, who), so the next estimate revision uses measured time.

### 13.2 Already planned and confirmed by this phase

- Immutable recipe versions with audited metadata corrections.
- Three comparison states (exact, related, different), needed here for jeerakasala and seeraga samba, and for basmati as a substitute.
- Identity\_unresolved relationships, needed for Memoni and Sindhi biryani.
- Cultural review recorded separately from verification status.

### 13.3 Open questions for Phase 2.6

- Should a claim’s status be calculated from its sources, or set by an editor with reasons? (Proposed: editor-set, with sources required.)
- How are provisional variants shown to logged-out readers: hidden, or listed with a label? (Proposed: hidden in V1.)
- Does a broader regional label get its own page in V1? (Proposed: no, only a mention on the dish page.)

## 14. Repository status and go/no-go

### 14.1 GitHub repository check (22 December 2026)

| Check | Finding |
| --- | --- |
| Remote repository github.com/amishasharma2220/dishverse | Exists, public, branch main, **no commits** (checked 22 December 2026) |
| Local clone at \~/projects/dishverse | **The folder exists, but access was not granted** (two prompts went unanswered), so its branch, status and remote could not be inspected |
| Staging copy | The documentation set was prepared in a fresh clone of the remote in a private cloud workspace, with nothing committed |
| Files changed in Amisha’s local folder | **None** |
| Commits, pushes, merges, deployments | **None** |

The proposed file tree, the scan results and the uncommitted diff are delivered with this report. Once folder access is granted, the files can be copied into the local clone without overwriting anything, and the local repository can be inspected read-only.

### 14.2 Status of the Phase 2.5 gates

| Gate | Status |
| --- | --- |
| Up to six variants investigated and tested | Met: 5 provisionally approved identities, 1 provisional |
| Source dossier per variant | Met: all 14 missing references resolved |
| Claim-level source matrix | Met: 38 claims classified (section 9.7) |
| One original recipe draft per variant | Met: 6 drafts, none copied, none tested |
| Statuses follow evidence | Met: 2 candidates for Source verified, 4 Draft, none Source verified |
| Cultural reviewers | **Not met**: none identified; recorded as pending |
| Kitchen testing | **Not met**: pending for all six |
| Effort recorded | Partly met: actions counted, hours estimated, none measured |
| Nothing built, bought, committed, pushed or deployed | Met |

### 14.3 Remaining blockers for Phase 2.6

**Starting Phase 2.6:** no longer blocked. Phase 2.6 was approved for architecture design on 22 December 2026.

**Carried forward: these block the public release, not engineering work**

3. Every source behind a published claim must be read in full (most were read through search extracts).
4. The Hyderabadi and Kolkata evidence review, before either recipe becomes Source verified.
5. At least one cultural reviewer per published variant; two for Memoni.
6. Kitchen tests for any recipe shown as Kitchen tested.
7. Repository: folder access, then a decision on committing the documentation set.
8. INDB licence reply, which blocks only nutrition features. Emailing the INDB authors still needs Amisha to send the message.

Phase 2.6 has not been started.

## 15. Remediation record, 22 December 2026

| Area | Change |
| --- | --- |
| Variant status | Five variants recorded as provisionally approved identities; Memoni provisional |
| Memoni | Community recognition investigated separately from spice level (section 3.4) |
| Sources | 14 missing references resolved (11 recovered, 2 replaced, 1 dropped); the earlier count of 13 corrected; 15 new sources added (S50 to S65, S63 unused) |
| Claims | Claim-level source matrix added (section 9.7): 18 verified, 9 single-source, 8 disputed, 3 unsupported |
| Recipes | Hyderabadi and Kolkata relabelled candidates for Source verified; Thalassery garnish made optional and marked disputed |
| Variant dossiers | Thalassery: Paris Restaurant origin claim, disputed garnish. Ambur: Baig evidence narrowed, heat level disputed |
| Effort | Measured and estimated figures separated; actual spend ₹0 |
| Reviews | Cultural review and kitchen testing shown as pending for every variant |
| Repository | Status updated (section 14.1) |
