-- Synthetic fixtures (Phase 2.6B; labelled is_synthetic in Phase 2.7). Culinary names come from Dishverse's own research; every source,
-- URL, person and quantity below is invented for testing. No restricted data. Runs as dv_owner.
SET search_path = content, ext, pg_catalog;
BEGIN;   -- one transaction: deferred checks (criteria, aliases, live recipes) run at commit

INSERT INTO editor(display_name) VALUES ('Editor A'), ('Editor B');

INSERT INTO unit(code,label,dimension,to_base,base_is_estimate) VALUES
 ('g','gram','mass',1,false), ('kg','kilogram','mass',1000,false),
 ('ml','millilitre','volume',1,false), ('l','litre','volume',1000,false),
 ('tsp','teaspoon','volume',5,false), ('tbsp','tablespoon','volume',15,false);
INSERT INTO unit(code,label,dimension) VALUES
 ('piece','piece','count'), ('pod','pod','count'), ('leaf','leaf','count'), ('cm','centimetre','length'), ('drop','drop','drops');

INSERT INTO allergen(code,label) VALUES ('milk','Milk'),('egg','Egg'),('tree_nut','Tree nuts'),('wheat','Wheat (gluten)'),('peanut','Peanut');
INSERT INTO licence VALUES
 ('ALL-RIGHTS-RESERVED','All rights reserved',NULL,false,true,false,false),
 ('CC-BY-SA-4.0','Creative Commons Attribution-ShareAlike 4.0','https://creativecommons.org/licenses/by-sa/4.0/',true,true,true,true),
 ('CC-BY-NC-4.0','Creative Commons Attribution-NonCommercial 4.0','https://creativecommons.org/licenses/by-nc/4.0/',false,true,false,true);
INSERT INTO preparation_state(slug,label) VALUES ('soaked','soaked'),('fried-crisp','fried crisp (birista)'),('chopped','chopped'),('hard-boiled','hard-boiled');
INSERT INTO technique(slug,label) VALUES ('dum','dum (sealed slow cooking)'),('par-boiling','par-boiling'),('layering','layering');
INSERT INTO equipment(slug,label) VALUES ('handi','heavy pot (handi)'),('tawa','flat griddle');
INSERT INTO classification_term VALUES ('course','main','Main course'),('course','side','Side dish'),
 ('meal','lunch','Lunch'),('meal','dinner','Dinner'),('meal','festive','Festive meal');

-- families, dish, variants
INSERT INTO dish_family(slug,name,is_neutral_grouping) VALUES ('rice-dishes','Rice dishes',true);
INSERT INTO dish(slug,name,identity_status) VALUES ('biryani','Biryani','approved'), ('pulao','Pulao','approved');
INSERT INTO dish_family_member SELECT f.id, d.id FROM dish_family f, dish d WHERE f.slug='rice-dishes';
INSERT INTO dish_classification SELECT d.id, t.scheme, t.code FROM dish d, classification_term t
 WHERE d.slug='biryani' AND (t.scheme, t.code) IN (('course','main'),('meal','festive'));
INSERT INTO variant(dish_id,slug,name,identity_status)
SELECT d.id, x.slug, x.name, x.st FROM dish d, (VALUES
  ('hyderabadi','Hyderabadi biryani','approved'), ('lucknowi','Lucknowi biryani','approved'),
  ('kolkata','Kolkata biryani','approved'), ('thalassery','Thalassery biryani','approved'),
  ('ambur','Ambur biryani','approved'), ('memoni','Memoni biryani','provisional')) x(slug,name,st)
 WHERE d.slug='biryani';
INSERT INTO culinary_name(dish_id,name,language,script,kind)
SELECT id,'biriyani','en','Latn','spelling' FROM dish WHERE slug='biryani' UNION ALL
SELECT id,'बिरयानी','hi','Deva','translation' FROM dish WHERE slug='biryani';
INSERT INTO culinary_name(variant_id,name,language,script,kind)
SELECT id,'Calcutta biryani','en','Latn','alternative_name' FROM variant WHERE slug='kolkata' UNION ALL
SELECT id,'Awadhi biryani','en','Latn','alternative_name' FROM variant WHERE slug='lucknowi';
INSERT INTO broader_label(dish_id,name,note) SELECT id,'Malabar biryani','Broader regional label' FROM dish WHERE slug='biryani';
INSERT INTO broader_label_member SELECT b.id, v.id FROM broader_label b, variant v WHERE v.slug='thalassery';
-- the four-part test, recorded per approved variant (synthetic rationales)
INSERT INTO variant_criterion(variant_id,criterion,result,rationale,assessed_by)
SELECT v.id, c, 'pass', 'Synthetic: criterion met in Phase 2.5 research', 1
  FROM variant v CROSS JOIN generate_series(1,4) c WHERE v.identity_status = 'approved';
INSERT INTO variant_criterion(variant_id,criterion,result,rationale,assessed_by)
SELECT v.id, 3, 'unresolved', 'Community recognition not yet confirmed by a Memon reviewer', 1 FROM variant v WHERE v.slug='memoni';

-- places
INSERT INTO place(slug,name,kind,is_historical,lat,lng,coordinates_verified) VALUES
 ('india','India','country',false,NULL,NULL,false),
 ('kerala','Kerala','state',false,NULL,NULL,false),
 ('kannur-district','Kannur district','district',false,NULL,NULL,false),
 ('thalassery-town','Thalassery','town',false,11.748,75.489,true),
 ('malabar','Malabar','historical_region',true,NULL,NULL,false),
 ('tamil-nadu','Tamil Nadu','state',false,NULL,NULL,false),
 ('tirupattur-district','Tirupattur district','district',false,NULL,NULL,false),
 ('vellore-district','Vellore district','district',false,NULL,NULL,false),
 ('ambur-town','Ambur','town',false,12.780,78.718,true),
 ('bengal','Bengal','historical_region',true,NULL,NULL,false),
 ('west-bengal','West Bengal','state',false,NULL,NULL,false),
 ('bangladesh','Bangladesh','country',false,NULL,NULL,false),
 ('kolkata-city','Kolkata','city',false,22.573,88.364,false),
 ('awadh','Awadh','historical_region',true,NULL,NULL,false),
 ('lucknow-city','Lucknow','city',false,26.847,80.946,false);
INSERT INTO place_link(from_place_id,to_place_id,link_type,valid_from_year,note)
SELECT a.id,b.id,x.t,x.y,x.n FROM (VALUES
 ('kerala','india','contained_in',NULL::smallint,NULL),
 ('kannur-district','kerala','contained_in',NULL,NULL),
 ('thalassery-town','kannur-district','contained_in',NULL,NULL),
 ('malabar','kerala','overlaps',NULL,NULL),
 ('tamil-nadu','india','contained_in',NULL,NULL),
 ('tirupattur-district','tamil-nadu','contained_in',2019,NULL),
 ('ambur-town','tirupattur-district','contained_in',2019,'Formerly in Vellore district'),
 ('vellore-district','tamil-nadu','contained_in',NULL,NULL),
 ('west-bengal','india','contained_in',NULL,NULL),
 ('kolkata-city','west-bengal','contained_in',NULL,NULL),
 ('bengal','west-bengal','overlaps',NULL,NULL),
 ('bengal','bangladesh','overlaps',NULL,NULL),
 ('awadh','lucknow-city','historically_related_to',NULL,NULL)) x(a,b,t,y,n)
JOIN place a ON a.slug=x.a JOIN place b ON b.slug=x.b;
-- the old district link, closed in 2019
INSERT INTO place_link(from_place_id,to_place_id,link_type,valid_to_year,note)
SELECT a.id,b.id,'contained_in',2019,'Before Tirupattur district was formed'
  FROM place a, place b WHERE a.slug='ambur-town' AND b.slug='vellore-district';
INSERT INTO community(slug,name) VALUES ('mappila','Mappila community'),('memon','Memon community');

-- synthetic sources
INSERT INTO source(source_key,source_type,title,publisher,url,isbn,credibility,licence_code,read_status,published_on,published_precision,is_synthetic)
VALUES
 ('S9001','official_page','Synthetic official tourism page','Example State Tourism','https://example.org/tourism/biryani',NULL,'A','ALL-RIGHTS-RESERVED','read_in_full','2024-01-01','year',true),
 ('S9002','news_article','Synthetic newspaper feature','Example Times','https://example.org/news/1',NULL,'B','ALL-RIGHTS-RESERVED','extract_only',NULL,'unknown',true),
 ('S9003','news_article','Synthetic second newspaper','Example Herald','https://example.org/news/2',NULL,'B','ALL-RIGHTS-RESERVED','read_in_full',NULL,'unknown',true),
 ('S9004','book','Synthetic community cookbook','Example Press',NULL,'9780000000002','A','ALL-RIGHTS-RESERVED','read_in_full','1981-01-01','year',true),
 ('S9005','news_article','Synthetic interview with a descendant','Example Weekly','https://example.org/news/3',NULL,'B','ALL-RIGHTS-RESERVED','read_in_full',NULL,'unknown',true),
 ('S9006','news_article','Synthetic profile quoting the same descendant','Example Daily','https://example.org/news/4',NULL,'B','ALL-RIGHTS-RESERVED','read_in_full',NULL,'unknown',true),
 ('S9007','official_page','Synthetic district heritage page','Example District','https://example.org/district/ambur',NULL,'A','ALL-RIGHTS-RESERVED','read_in_full',NULL,'unknown',true),
 ('S9008','book','Synthetic regional food history','Example University Press',NULL,'9780000000019','A','ALL-RIGHTS-RESERVED','read_in_full','2005-01-01','year',true),
 ('S9009','web_page','Synthetic recipe blog','Example Blog','https://example.org/blog/1',NULL,'C','ALL-RIGHTS-RESERVED','read_in_full',NULL,'unknown',true);
INSERT INTO source(source_key,source_type,title,publisher,url,credibility,licence_code,read_status,permitted_use,restricted_reason,is_synthetic)
VALUES ('S9010','dataset','Synthetic research-only recipe corpus','Example Lab','https://example.org/corpus','B','ALL-RIGHTS-RESERVED','read_in_full','no_use','research-only licence',true);

-- claims (editor-assigned status with rationale)
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,historical_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9020','Thalassery biryani uses kaima or jeerakasala rice, not basmati','characteristic',v.id,'verified','not_applicable','high',
       'Official page and a cookbook agree independently',1,now(),true FROM variant v WHERE v.slug='thalassery';
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,historical_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9025','Cashews and raisins are typical of Thalassery biryani','characteristic',v.id,'disputed','not_applicable','low',
       'One travel feature lists them; a community voice rejects raisins',1,now(),true FROM variant v WHERE v.slug='thalassery';
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,historical_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9018','Potatoes were added to Kolkata biryani to save money','historical',v.id,'disputed','contested','low',
       'Two accounts against one descendant voice reported twice',1,now(),true FROM variant v WHERE v.slug='kolkata';
INSERT INTO claim(claim_key,statement,kind,dish_id,evidence_status,historical_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9004','Mumtaz Mahal invented biryani','origin',d.id,'unsupported','unsupported','low',
       'Repetitions of a legend with no original source',1,now(),true FROM dish d WHERE d.slug='biryani';
INSERT INTO claim(claim_key,statement,kind,variant_id,evidence_status,historical_status,confidence,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9028','Ambur biryani uses seeraga samba rice','characteristic',v.id,'verified','not_applicable','high',
       'Two official sources agree',1,now(),true FROM variant v WHERE v.slug='ambur';
INSERT INTO claim(claim_key,statement,kind,variant_id,is_synthetic) SELECT 'C9037','Memoni biryani uses potato, yoghurt and fried onion','characteristic',v.id,true FROM variant v WHERE v.slug='memoni';
INSERT INTO claim(claim_key,statement,kind,dish_id,variant_id,evidence_status,rationale,assessed_by,assessed_at,is_synthetic)
SELECT 'C9050','Biryani and pulao are separate dishes in a neutral rice grouping','relationship',d.id,NULL,'verified','Taxonomy decision with sources',1,now(),true FROM dish d WHERE d.slug='biryani';

INSERT INTO claim_evidence(claim_id,source_id,stance,locator,paraphrase)
SELECT c.id,s.id,'supports','section 2','Names short-grain rice' FROM claim c, source s WHERE c.claim_key='C9020' AND s.source_key IN ('S9001','S9004');
INSERT INTO claim_evidence_group(claim_id,label,rationale)
SELECT id,'Descendant account','Both articles quote the same person' FROM claim WHERE claim_key='C9018';
INSERT INTO claim_evidence(claim_id,source_id,stance,group_id)
SELECT c.id,s.id,'contradicts',g.id FROM claim c JOIN claim_evidence_group g ON g.claim_id=c.id, source s
 WHERE c.claim_key='C9018' AND s.source_key IN ('S9005','S9006');
INSERT INTO claim_evidence(claim_id,source_id,stance)
SELECT c.id,s.id,'supports' FROM claim c, source s WHERE c.claim_key='C9018' AND s.source_key IN ('S9002','S9003');
INSERT INTO claim_evidence(claim_id,source_id,stance)
SELECT c.id,s.id,'repeats_legend' FROM claim c, source s WHERE c.claim_key='C9004' AND s.source_key IN ('S9003','S9005');
INSERT INTO claim_evidence(claim_id,source_id,stance)
SELECT c.id,s.id,'supports' FROM claim c, source s WHERE c.claim_key='C9028' AND s.source_key IN ('S9007','S9008');
INSERT INTO claim_evidence(claim_id,source_id,stance)
SELECT c.id,s.id,'supports' FROM claim c, source s WHERE c.claim_key='C9050' AND s.source_key IN ('S9001','S9008');
INSERT INTO claim_evidence(claim_id,source_id,stance)
SELECT c.id,s.id,x.st FROM claim c, source s, (VALUES ('S9003','supports'),('S9005','contradicts')) x(k,st)
 WHERE c.claim_key='C9025' AND s.source_key = x.k;

INSERT INTO culinary_relationship(from_dish_id,to_dish_id,rel_type,claim_id)
SELECT a.id,b.id,'related_to',c.id FROM dish a, dish b, claim c WHERE a.slug='biryani' AND b.slug='pulao' AND c.claim_key='C9050';

INSERT INTO culinary_association(variant_id,place_id,role,claim_id)
SELECT v.id,p.id,'traditional_area',c.id FROM variant v, place p, claim c
 WHERE v.slug='thalassery' AND p.slug='thalassery-town' AND c.claim_key='C9020';
INSERT INTO culinary_association(variant_id,community_id,role,claim_id)
SELECT v.id,m.id,'community_association',c.id FROM variant v, community m, claim c
 WHERE v.slug='thalassery' AND m.slug='mappila' AND c.claim_key='C9020';
INSERT INTO culinary_association(variant_id,place_id,role,claim_id)
SELECT v.id,p.id,'traditional_area',c.id FROM variant v, place p, claim c
 WHERE v.slug='ambur' AND p.slug='ambur-town' AND c.claim_key='C9028';
INSERT INTO culinary_association(variant_id,place_id,role,claim_id)
SELECT v.id,p.id,'origin_claim',c.id FROM variant v, place p, claim c
 WHERE v.slug='kolkata' AND p.slug='kolkata-city' AND c.claim_key='C9018';

-- ingredients
INSERT INTO ingredient(slug,canonical_name,kind,composition_declared,animal_origin,allergen_profile) VALUES
 ('basmati-rice','Basmati rice','single',false,'none','complete'),
 ('jeerakasala-rice','Jeerakasala (kaima) rice','single',false,'none','complete'),
 ('seeraga-samba-rice','Seeraga samba rice','single',false,'none','complete'),
 ('chicken','Chicken','single',false,'meat','complete'),
 ('goat-meat','Goat meat','single',false,'meat','complete'),
 ('ghee','Ghee','single',false,'dairy','complete'),
 ('yoghurt','Yoghurt','single',false,'dairy','complete'),
 ('cashew','Cashew nuts','single',false,'none','complete'),
 ('raisin','Raisins','single',false,'none','complete'),
 ('garam-masala','Garam masala','composite',false,'none','incomplete'),
 ('house-biryani-blend','House biryani blend (declared)','composite',true,'none','complete'),
 ('green-cardamom','Green cardamom','single',false,'none','complete'),
 ('clove','Clove','single',false,'none','complete'),
 ('wheat-flour','Wheat flour','single',false,'none','complete'),
 ('egg','Hen egg','single',false,'egg','complete'),
 ('potato','Potato','single',false,'none','complete'),
 ('turmeric','Turmeric','single',false,'none','complete'),
 ('coriander-leaf','Coriander leaves','single',false,'none','complete'),
 ('coriander-seed','Coriander seed','single',false,'none','complete'),
 ('cinnamon','Cinnamon','single',false,'none','complete'),
 ('cassia','Cassia','single',false,'none','complete');
INSERT INTO ingredient_component SELECT c.id, x.id FROM ingredient c, ingredient x
 WHERE c.slug='house-biryani-blend' AND x.slug IN ('green-cardamom','clove');
INSERT INTO ingredient_allergen(ingredient_id,allergen_code,status,basis) SELECT id,'milk','contains','dairy product' FROM ingredient WHERE slug IN ('ghee','yoghurt');
INSERT INTO ingredient_allergen(ingredient_id,allergen_code,status,basis) SELECT id,'tree_nut','contains','cashew is a tree nut' FROM ingredient WHERE slug='cashew';
INSERT INTO ingredient_allergen(ingredient_id,allergen_code,status,basis) SELECT id,'wheat','contains','wheat' FROM ingredient WHERE slug='wheat-flour';
INSERT INTO ingredient_allergen(ingredient_id,allergen_code,status,basis) SELECT id,'egg','contains','egg' FROM ingredient WHERE slug='egg';
INSERT INTO ingredient_form(ingredient_id,slug,label) SELECT id,'aged-raw','aged, raw' FROM ingredient WHERE slug='basmati-rice';
INSERT INTO ingredient_form(ingredient_id,slug,label) SELECT id,x.s,x.l FROM ingredient, (VALUES ('fresh','fresh'),('dried','dried')) x(s,l) WHERE slug='coriander-leaf';
INSERT INTO ingredient_form(ingredient_id,slug,label) SELECT id,x.s,x.l FROM ingredient, (VALUES ('whole','whole'),('ground','ground')) x(s,l) WHERE slug='coriander-seed';
INSERT INTO ingredient_form(ingredient_id,slug,label) SELECT id,x.s,x.l FROM ingredient, (VALUES ('whole','whole'),('ground','ground')) x(s,l) WHERE slug='cassia';
-- a form-specific allergen: synthetic "dusted" raisins processed with wheat flour
INSERT INTO ingredient_form(ingredient_id,slug,label) SELECT id,'flour-dusted','flour-dusted' FROM ingredient WHERE slug='raisin';
INSERT INTO ingredient_allergen(ingredient_id,form_id,allergen_code,status,basis)
SELECT i.id,f.id,'wheat','contains','synthetic: dusted with wheat flour' FROM ingredient i JOIN ingredient_form f ON f.ingredient_id=i.id
 WHERE i.slug='raisin' AND f.slug='flour-dusted';
-- ingredient-specific conversions (synthetic values)
INSERT INTO ingredient_unit_conversion(ingredient_id,unit_code,grams_per_unit,is_estimate,basis)
SELECT id,'tsp',2.5,true,'synthetic: weighed for testing' FROM ingredient WHERE slug='turmeric' UNION ALL
SELECT id,'piece',150,true,'synthetic: one medium potato' FROM ingredient WHERE slug='potato';
INSERT INTO ingredient_relation
SELECT least(a.id,b.id), greatest(a.id,b.id), 'related', 'Both short-grain aromatic rices; never an exact match'
  FROM ingredient a, ingredient b WHERE a.slug='jeerakasala-rice' AND b.slug='seeraga-samba-rice';
INSERT INTO ingredient_relation
SELECT least(a.id,b.id), greatest(a.id,b.id), 'related', 'dalchini is used for both in India'
  FROM ingredient a, ingredient b WHERE a.slug='cinnamon' AND b.slug='cassia';

INSERT INTO ingredient_alias(ingredient_id,alias,language,script,is_ambiguous,ambiguity_note)
SELECT id,'haldi','hi-Latn','Latn',false,NULL FROM ingredient WHERE slug='turmeric' UNION ALL
SELECT id,'हल्दी','hi','Deva',false,NULL FROM ingredient WHERE slug='turmeric' UNION ALL
SELECT id,'धनिया','hi','Deva',true,'Means the leaf or the seed; the form decides' FROM ingredient WHERE slug='coriander-leaf' UNION ALL
SELECT id,'धनिया','hi','Deva',true,'Means the leaf or the seed; the form decides' FROM ingredient WHERE slug='coriander-seed' UNION ALL
SELECT id,'dhaniya','hi-Latn','Latn',true,'Means the leaf or the seed' FROM ingredient WHERE slug='coriander-leaf' UNION ALL
SELECT id,'dhaniya','hi-Latn','Latn',true,'Means the leaf or the seed' FROM ingredient WHERE slug='coriander-seed' UNION ALL
SELECT id,'jeera samba','en','Latn',false,NULL FROM ingredient WHERE slug='seeraga-samba-rice' UNION ALL
SELECT id,'kaima rice','en','Latn',false,NULL FROM ingredient WHERE slug='jeerakasala-rice' UNION ALL
SELECT id,'dalchini','hi-Latn','Latn',true,'Usually cassia in India' FROM ingredient WHERE slug='cinnamon' UNION ALL
SELECT id,'dalchini','hi-Latn','Latn',true,'Usually cassia in India' FROM ingredient WHERE slug='cassia';

INSERT INTO variant_characteristic(variant_id,aspect,ingredient_id,value_text,typicality,claim_id)
SELECT v.id,'rice',i.id,'Kaima or jeerakasala, short grain','typical',c.id FROM variant v, ingredient i, claim c
 WHERE v.slug='thalassery' AND i.slug='jeerakasala-rice' AND c.claim_key='C9020';
INSERT INTO variant_characteristic(variant_id,aspect,value_text,typicality,claim_id)
SELECT v.id,'distinctive_addition','Cashews and raisins','disputed',c.id FROM variant v, claim c
 WHERE v.slug='thalassery' AND c.claim_key='C9025';
INSERT INTO variant_characteristic(variant_id,aspect,ingredient_id,value_text,typicality,claim_id)
SELECT v.id,'rice',i.id,'Seeraga samba, short grain','typical',c.id FROM variant v, ingredient i, claim c
 WHERE v.slug='ambur' AND i.slug='seeraga-samba-rice' AND c.claim_key='C9028';

-- ---------- editorial approvals through the controlled functions ----------
SELECT approve_claim_for_publication(id, 1) FROM claim WHERE claim_key IN ('C9020','C9028','C9050');
SELECT approve_claim_for_publication(id, 1, 'Shown as disputed: one source lists both, a community voice rejects raisins')
  FROM claim WHERE claim_key = 'C9025';
SELECT approve_characteristic_for_publication(vc.id, 1) FROM variant_characteristic vc;

-- ---------- two synthetic published recipes (search and comparison demonstrations) ----------
CREATE FUNCTION pg_temp.ok_checklist() RETURNS jsonb LANGUAGE sql AS $$
  SELECT '{"quantities_checked":true,"times_checked":true,"scaling_checked":true,"food_safety_checked":true,
           "allergens_checked":true,"claims_match_sources":true,"originality_checked":true,
           "reviewer_notes":"Synthetic review for automated tests"}'::jsonb $$;

INSERT INTO recipe(slug,dish_id,is_synthetic) SELECT 'fixture-search-demo', id, true FROM dish WHERE slug='biryani';
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
SELECT id,1,'Fixture: search demo',4,10,10,20,1,1 FROM recipe WHERE slug='fixture-search-demo';
INSERT INTO ingredient_group(version_id,position,name) SELECT id,1,'Spices' FROM recipe_version WHERE title='Fixture: search demo';
INSERT INTO recipe_ingredient(version_id,group_id,position,ingredient_id,form_id,quantity_min,unit_code)
SELECT g.version_id,g.id,row_number() OVER (ORDER BY i.slug),i.id,f.id,1,'tsp'
  FROM ingredient_group g, ingredient i LEFT JOIN ingredient_form f ON f.ingredient_id=i.id AND f.slug IN ('fresh','ground')
 WHERE g.name='Spices' AND i.slug IN ('turmeric','coriander-leaf','coriander-seed','cassia');
INSERT INTO recipe_step(version_id,position,instruction) SELECT id,1,'Synthetic step.' FROM recipe_version WHERE title='Fixture: search demo';
INSERT INTO recipe_version_claim SELECT v.id,c.id,'characteristic' FROM recipe_version v, claim c WHERE v.title='Fixture: search demo' AND c.claim_key='C9050';
SELECT lock_version((SELECT id FROM recipe_version WHERE title='Fixture: search demo'),1);
SELECT record_verification((SELECT id FROM recipe_version WHERE title='Fixture: search demo'),'source_verified','passed',2,'synthetic evidence check');
SELECT record_verification((SELECT id FROM recipe_version WHERE title='Fixture: search demo'),'editorial_reviewed','passed',2,'synthetic review',pg_temp.ok_checklist());
SELECT publish_recipe_version((SELECT id FROM recipe_version WHERE title='Fixture: search demo'),1,'search demo', true);

INSERT INTO recipe(slug,dish_id,variant_id,is_synthetic) SELECT 'fixture-ambur', d.id, v.id, true FROM dish d JOIN variant v ON v.dish_id=d.id WHERE v.slug='ambur';
INSERT INTO recipe_version(recipe_id,version_no,title,yield_servings,active_min,cooking_min,total_min,scale_min,scale_max)
SELECT id,1,'Fixture: Ambur',6,60,55,115,0.5,1.5 FROM recipe WHERE slug='fixture-ambur';
INSERT INTO ingredient_group(version_id,position,name) SELECT id,1,'Main' FROM recipe_version WHERE title='Fixture: Ambur';
INSERT INTO recipe_ingredient(version_id,group_id,position,ingredient_id,quantity_min,unit_code)
SELECT g.version_id,g.id,row_number() OVER (ORDER BY i.slug),i.id,600,'g' FROM ingredient_group g, ingredient i
 WHERE g.name='Main' AND i.slug IN ('seeraga-samba-rice','goat-meat','yoghurt');
INSERT INTO recipe_ingredient(version_id,group_id,position,ingredient_id,form_id,quantity_min,unit_code)
SELECT g.version_id,g.id,4,i.id,f.id,1,'tsp' FROM ingredient_group g, ingredient i JOIN ingredient_form f ON f.ingredient_id=i.id AND f.slug='whole'
 WHERE g.name='Main' AND i.slug='cassia';
INSERT INTO recipe_step(version_id,position,instruction) SELECT id,1,'Synthetic step.' FROM recipe_version WHERE title='Fixture: Ambur';
INSERT INTO recipe_version_claim SELECT v.id,c.id,'characteristic' FROM recipe_version v, claim c WHERE v.title='Fixture: Ambur' AND c.claim_key='C9028';
SELECT lock_version((SELECT id FROM recipe_version WHERE title='Fixture: Ambur'),1);
SELECT record_verification((SELECT id FROM recipe_version WHERE title='Fixture: Ambur'),'source_verified','passed',2,'synthetic evidence check');
SELECT record_verification((SELECT id FROM recipe_version WHERE title='Fixture: Ambur'),'editorial_reviewed','passed',2,'synthetic review',pg_temp.ok_checklist());
SELECT publish_recipe_version((SELECT id FROM recipe_version WHERE title='Fixture: Ambur'),1,'comparison demo', true);
COMMIT;
