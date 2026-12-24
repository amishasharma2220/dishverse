// Structured research files: their shape, and loading a dataset directory through its dataset.json.
import { readFileSync, readdirSync, existsSync, statSync } from "node:fs";
import { join } from "node:path";
import { z } from "zod";
import { CliError } from "./db.mts";

const slug = z.string().regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/, "lowercase words joined by single hyphens");
const text = z.string().trim().min(1);
const lang = z.string().regex(/^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$/);
const script = z.string().regex(/^[A-Z][a-z]{3}$/);
const decimal = z.string().regex(/^\d+(\.\d+)?$/, "a decimal number written as a string, for example \"0.5\"");
const sourceKey = z.string().regex(/^S[0-9]{2,5}$/);
const claimKey = z.string().regex(/^C[0-9]{2,6}$/);

const name = z.object({
  name: text, language: lang, script, kind: z.enum(["alternative_name", "spelling", "translation", "transliteration", "regional_name"]),
}).strict();

export const vocabularyFile = z.object({
  $comment: z.string().optional(),
  units: z.array(z.object({ code: z.string().regex(/^[a-z_]+$/), label: text, dimension: z.enum(["mass", "volume", "count", "length", "drops"]), toBase: z.number().positive().optional() }).strict()),
  licences: z.array(z.object({ code: text, label: text, url: z.string().url().optional(), allowsCommercial: z.boolean(), requiresAttribution: z.boolean(), allowsDerivatives: z.boolean(), shareAlike: z.boolean() }).strict()),
  preparationStates: z.array(z.object({ slug, label: text }).strict()),
  techniques: z.array(z.object({ slug, label: text }).strict()),
  equipment: z.array(z.object({ slug, label: text }).strict()),
}).strict();

const criterion = z.object({ criterion: z.number().int().min(1).max(4), result: z.enum(["pass", "partial", "fail", "unresolved"]), rationale: text }).strict();
export const dishFile = z.object({
  $comment: z.string().optional(),
  family: z.object({ slug, name: text, isNeutralGrouping: z.boolean() }).strict().optional(),
  dish: z.object({ slug, name: text, identityStatus: z.enum(["approved", "provisional", "unresolved", "rejected"]), names: z.array(name) }).strict(),
  variants: z.array(z.object({
    slug, name: text, identityStatus: z.enum(["approved", "provisional", "rejected"]), names: z.array(name), criteria: z.array(criterion).length(4),
  }).strict()),
  broaderLabels: z.array(z.object({ name: text, note: text, variants: z.array(slug) }).strict()).default([]),
}).strict();

const association = z.object({
  variant: slug, place: slug.optional(), community: slug.optional(),
  role: z.enum(["origin_claim", "traditional_area", "popular_in", "diaspora", "community_association", "influenced_by"]), claim: claimKey,
}).strict().refine((a) => (a.place ? 1 : 0) + (a.community ? 1 : 0) === 1, "an association names exactly one place or community");
export const placesFile = z.object({
  $comment: z.string().optional(),
  places: z.array(z.object({
    slug, name: text, kind: z.enum(["country", "state", "province", "district", "city", "town", "neighbourhood", "historical_region", "historical_polity", "culinary_area"]),
    isHistorical: z.boolean(), lat: z.number().min(-90).max(90).optional(), lng: z.number().min(-180).max(180).optional(),
    validFromYear: z.number().int().optional(), validToYear: z.number().int().optional(), note: text.optional(),
  }).strict().refine((p) => (p.lat === undefined) === (p.lng === undefined), "give both lat and lng, or neither")).default([]),
  links: z.array(z.object({ from: slug, to: slug, type: z.enum(["contained_in", "overlaps", "historically_related_to"]) }).strict()).default([]),
  communities: z.array(z.object({ slug, name: text }).strict()).default([]),
  associations: z.array(association).default([]),
}).strict();

export const sourcesFile = z.object({
  $comment: z.string().optional(),
  excluded: z.array(z.object({ key: sourceKey, reason: text }).strict()).default([]),
  sources: z.array(z.object({
    key: sourceKey, type: z.enum(["web_page", "news_article", "official_page", "book", "book_chapter", "journal_article", "archive_record", "wiki", "dataset", "cookbook"]),
    title: text, publisher: text.optional(), author: text.optional(), url: z.string().regex(/^https?:\/\/\S+$/).optional(), archiveRef: text.optional(),
    publishedOn: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional(), publishedPrecision: z.enum(["day", "month", "year", "unknown"]),
    credibility: z.enum(["A", "B", "C", "D"]), licence: text, permittedUse: z.enum(["cite_only", "reuse_with_attribution", "no_use"]),
    readStatus: z.enum(["not_read", "extract_only", "read_in_full"]), note: text.optional(),
  }).strict().refine((s) => s.url || s.archiveRef, "a source needs a URL or an archive reference")
    .refine((s) => (s.publishedPrecision === "unknown") === (s.publishedOn === undefined), "publishedOn goes with a known precision")),
}).strict();

const status = z.enum(["verified", "single_source", "disputed", "unsupported"]);
export const claimsFile = z.object({
  $comment: z.string().optional(),
  groups: z.array(z.object({ key: z.string().min(1), label: text, rationale: text }).strict()).default([]),
  claims: z.array(z.object({
    key: claimKey, statement: text, kind: z.enum(["historical", "characteristic", "naming", "origin", "relationship", "other"]),
    dish: slug.optional(), variant: slug.optional(), community: slug.optional(), place: slug.optional(), ingredient: slug.optional(),
    proposedStatus: status.nullable(), proposedHistoricalStatus: z.enum(["established", "widely_held", "contested", "unsupported"]).optional(),
    researchNote: text.optional(),
    evidence: z.array(z.object({
      source: sourceKey, stance: z.enum(["supports", "contradicts", "qualifies", "repeats_legend"]), group: z.string().optional(), locator: text.optional(), paraphrase: text.optional(),
    }).strict()),
  }).strict().refine((c) => [c.dish, c.variant, c.community, c.place, c.ingredient].filter(Boolean).length >= 1, "a claim needs a subject")),
}).strict();

const ingredientAlias = z.object({ alias: text, language: lang, script, ambiguityNote: z.string().nullable().optional() }).strict();
export const ingredientsFile = z.object({
  $comment: z.string().optional(),
  allergens: z.array(z.object({ code: z.string().regex(/^[a-z_]+$/), label: text }).strict()).default([]),
  formAllergens: z.array(z.object({ ingredient: slug, form: slug, allergen: z.string(), status: z.enum(["contains", "may_contain"]), basis: text }).strict()).default([]),
  ingredients: z.array(z.object({
    slug, name: text, kind: z.enum(["single", "composite", "bundle"]), animalOrigin: z.enum(["none", "meat", "fish_seafood", "egg", "dairy", "honey", "unknown"]),
    allergenProfile: z.enum(["complete", "incomplete"]), forms: z.array(z.object({ slug, label: text }).strict()),
    allergens: z.array(z.object({ allergen: z.string(), status: z.enum(["contains", "may_contain"]), basis: text }).strict()).optional(),
    aliases: z.array(ingredientAlias).optional(), components: z.array(slug).optional(), compositionDeclared: z.boolean().optional(), note: text.optional(),
  }).strict()),
  relations: z.array(z.object({ a: slug, b: slug, relation: z.enum(["related", "commonly_confused"]), note: text }).strict()).default([]),
}).strict();

export const characteristicsFile = z.object({
  $comment: z.string().optional(),
  characteristics: z.array(z.object({
    variant: slug, aspect: z.enum(["rice", "protein", "method", "cooking_liquid", "distinctive_addition", "heat_level", "fat", "tomato", "accompaniment", "occasion", "texture", "other"]),
    value: text, typicality: z.enum(["typical", "common_alternative", "optional", "disputed"]), claim: claimKey, ingredient: slug.optional(),
  }).strict()),
}).strict();

const line = z.object({
  ingredient: slug, form: slug.optional(), prep: slug.optional(), detail: text.optional(), qty: decimal.optional(), qtyMax: decimal.optional(), unit: z.string().optional(),
  qual: z.enum(["to_taste", "as_needed", "for_frying", "for_garnish"]).optional(), optional: z.boolean().optional(), alt: z.number().int().min(1).optional(),
  role: z.enum(["eaten", "not_eaten_contact"]).optional(), note: text.optional(),
}).strict()
  .refine((l) => (l.qty === undefined) === (l.unit === undefined), "qty and unit go together")
  .refine((l) => l.qty !== undefined || l.qual !== undefined || l.optional, "a line needs a quantity, a qualitative amount, or to be optional");
export const recipeFile = z.object({
  $comment: z.string().optional(),
  recipe: z.object({
    slug, variant: slug.optional(), dish: slug.optional(), title: text, intro: text.optional(), yieldServings: z.number().int().positive(),
    activeMin: z.number().int().min(0), cookingMin: z.number().int().min(0), marinatingMin: z.number().int().min(0).optional(), restingMin: z.number().int().min(0).optional(),
    totalMin: z.number().int().min(0), stepsOverlapNote: text.optional(), difficulty: z.enum(["easy", "medium", "hard"]),
    scaleMin: decimal, scaleMax: decimal, scaleNote: text.nullable().optional(), foodSafetyNote: text.optional(),
    researchDietNote: text.optional(), researchSourcesNote: text.optional(),
    equipment: z.array(z.object({ equipment: slug, note: text.optional() }).strict()),
    techniques: z.array(slug),
    claims: z.array(z.object({ claim: claimKey, reliance: z.enum(["characteristic", "optional_feature"]) }).strict()),
    groups: z.array(z.object({ name: text, lines: z.array(line).min(1) }).strict()).min(1),
    steps: z.array(z.object({ instruction: text, techniques: z.array(slug).default([]), timerMinutes: z.number().positive().optional(), timerLabel: text.optional() }).strict()
      .refine((s) => (s.timerMinutes === undefined) === (s.timerLabel === undefined), "a timer needs a label")).min(1),
  }).strict().refine((r) => r.variant || r.dish, "a recipe names its variant or dish"),
}).strict();

export const manifestFile = z.object({
  $comment: z.string().optional(),
  name: text,
  synthetic: z.boolean(),
  files: z.array(z.string().min(1)).min(1),
}).strict();

export type Vocabulary = z.infer<typeof vocabularyFile>;
export type DishData = z.infer<typeof dishFile>;
export type PlacesData = z.infer<typeof placesFile>;
export type SourcesData = z.infer<typeof sourcesFile>;
export type ClaimsData = z.infer<typeof claimsFile>;
export type IngredientsData = z.infer<typeof ingredientsFile>;
export type CharacteristicsData = z.infer<typeof characteristicsFile>;
export type RecipeData = z.infer<typeof recipeFile>["recipe"];

export interface Dataset {
  name: string;
  synthetic: boolean;
  vocabulary: Vocabulary[];
  dishes: DishData[];
  places: PlacesData[];
  sources: SourcesData[];
  claims: ClaimsData[];
  ingredients: IngredientsData[];
  characteristics: CharacteristicsData[];
  recipes: RecipeData[];
}

function readJson(path: string): unknown {
  try {
    return JSON.parse(readFileSync(path, "utf8"));
  } catch (e) {
    throw new CliError(`${path}: ${(e as Error).message}`);
  }
}

function parse<T extends z.ZodTypeAny>(schema: T, data: unknown, path: string): z.infer<T> {
  const r = schema.safeParse(data);
  if (!r.success) {
    const issues = r.error.issues.slice(0, 8).map((i) => `  ${i.path.join(".") || "(file)"}: ${i.message}`).join("\n");
    throw new CliError(`${path} is not valid:\n${issues}`);
  }
  return r.data;
}

// Reads dataset.json and every file it lists, in order. A listed folder means every .json file in it.
export function loadDataset(dir: string): Dataset {
  const manifestPath = join(dir, "dataset.json");
  if (!existsSync(manifestPath)) throw new CliError(`${dir} has no dataset.json`);
  const manifest = parse(manifestFile, readJson(manifestPath), manifestPath);
  const ds: Dataset = { name: manifest.name, synthetic: manifest.synthetic, vocabulary: [], dishes: [], places: [], sources: [], claims: [], ingredients: [], characteristics: [], recipes: [] };
  const paths: string[] = [];
  for (const f of manifest.files) {
    const p = join(dir, f);
    if (!existsSync(p)) throw new CliError(`${manifestPath} lists ${f}, which does not exist`);
    if (statSync(p).isDirectory()) {
      for (const x of readdirSync(p).filter((n) => n.endsWith(".json")).sort()) paths.push(join(p, x));
    } else paths.push(p);
  }
  for (const p of paths) {
    const data = readJson(p) as Record<string, unknown>;
    if ("units" in data) ds.vocabulary.push(parse(vocabularyFile, data, p));
    else if ("dish" in data) ds.dishes.push(parse(dishFile, data, p));
    else if ("places" in data || "associations" in data) ds.places.push(parse(placesFile, data, p));
    else if ("sources" in data) ds.sources.push(parse(sourcesFile, data, p));
    else if ("claims" in data) ds.claims.push(parse(claimsFile, data, p));
    else if ("ingredients" in data) ds.ingredients.push(parse(ingredientsFile, data, p));
    else if ("characteristics" in data) ds.characteristics.push(parse(characteristicsFile, data, p));
    else if ("recipe" in data) ds.recipes.push(parse(recipeFile, data, p).recipe);
    else throw new CliError(`${p}: unknown kind of file`);
  }
  if (ds.synthetic) {
    // synthetic datasets add invented sources, claims and recipes only; shared records come from real datasets
    const shared = ds.vocabulary.length + ds.dishes.length + ds.ingredients.length +
      ds.places.reduce((n, f) => n + f.places.length + f.links.length + f.communities.length, 0);
    if (shared > 0) throw new CliError(`${dir} is synthetic, so it may hold only sources, claims, characteristics, associations and recipes`);
  }
  return ds;
}
