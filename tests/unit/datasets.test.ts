import { mkdtempSync, writeFileSync, cpSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { loadDataset } from "../../src/cli/datasets.mts";

const research = loadDataset("data/research/biryani");
const demo = loadDataset("data/synthetic-demo");
const sources = research.sources.flatMap((f) => f.sources);
const claims = research.claims.flatMap((f) => f.claims);
const ingredients = new Set(research.ingredients.flatMap((f) => f.ingredients.map((i) => i.slug)));

describe("biryani research dataset", () => {
  it("holds the Phase 2.5 registry: 61 sources, 50 claims, six recipes", () => {
    expect(research.synthetic).toBe(false);
    expect(sources).toHaveLength(61);
    expect(claims).toHaveLength(50);
    expect(research.recipes.map((r) => r.variant).sort()).toEqual(["ambur", "hyderabadi", "kolkata", "lucknowi", "memoni", "thalassery"]);
  });

  it("marks no source as read in full (section 9.1: most were read through extracts)", () => {
    expect(sources.filter((s) => s.readStatus === "read_in_full")).toEqual([]);
    expect(sources.filter((s) => s.readStatus === "not_read").map((s) => s.key).sort()).toEqual(["S22", "S49"]);
  });

  it("keeps the research's proposed statuses as proposals: 18 verified, 9 single-source, 8 disputed, 3 unsupported", () => {
    const count = (s: string | null) => claims.filter((c) => c.proposedStatus === s).length;
    expect([count("verified"), count("single_source"), count("disputed"), count("unsupported")]).toEqual([18, 9, 8, 3]);
    expect(count(null)).toBe(12); // the association claims, which have no evidence yet
  });

  it("cites only sources it defines", () => {
    const keys = new Set(sources.map((s) => s.key));
    expect(claims.flatMap((c) => c.evidence.map((e) => e.source)).filter((k) => !keys.has(k))).toEqual([]);
  });

  it("keeps Memoni provisional and the other five variants approved", () => {
    const variants = research.dishes[0].variants;
    expect(variants.find((v) => v.slug === "memoni")?.identityStatus).toBe("provisional");
    expect(variants.filter((v) => v.identityStatus === "approved")).toHaveLength(5);
  });

  it("gives every recipe line a dictionary ingredient and every relied-on claim a definition", () => {
    const claimKeys = new Set(claims.map((c) => c.key));
    for (const r of research.recipes) {
      expect(r.groups.flatMap((g) => g.lines.map((l) => l.ingredient)).filter((i) => !ingredients.has(i))).toEqual([]);
      expect(r.claims.map((c) => c.claim).filter((k) => !claimKeys.has(k))).toEqual([]);
    }
  });

  it("carries the drafts' times exactly as written in Phase 2.5", () => {
    const total = Object.fromEntries(research.recipes.map((r) => [r.variant, r.totalMin]));
    expect(total).toEqual({ hyderabadi: 395, lucknowi: 270, kolkata: 330, thalassery: 200, ambur: 185, memoni: 285 });
  });

  it("writes every food-safety note so it stands on its own (no 'as above')", () => {
    for (const r of research.recipes) expect(r.foodSafetyNote ?? "").not.toMatch(/as above|as for 5\.|section \d/i);
  });
});

describe("synthetic demo dataset", () => {
  it("is labelled synthetic and every recipe title says so", () => {
    expect(demo.synthetic).toBe(true);
    for (const r of demo.recipes) expect(r.title.startsWith("Synthetic demo:")).toBe(true);
    for (const c of demo.claims.flatMap((f) => f.claims)) expect(c.statement.startsWith("Synthetic demo claim:")).toBe(true);
  });

  it("uses keys that cannot collide with research keys", () => {
    for (const s of demo.sources.flatMap((f) => f.sources)) expect(s.key).toMatch(/^S9\d{4}$/);
    for (const c of demo.claims.flatMap((f) => f.claims)) expect(c.key).toMatch(/^C9\d{4}$/);
  });

  it("uses only ingredients from the research dictionary", () => {
    for (const r of demo.recipes) expect(r.groups.flatMap((g) => g.lines.map((l) => l.ingredient)).filter((i) => !ingredients.has(i))).toEqual([]);
  });
});

describe("dataset validation", () => {
  function copyWith(change: (dir: string) => void) {
    const dir = mkdtempSync(join(tmpdir(), "dv-dataset-"));
    cpSync("data/research/biryani", dir, { recursive: true });
    change(dir);
    return dir;
  }

  it("names the field that is wrong", () => {
    const dir = copyWith((d) => {
      const f = JSON.parse(readFileSync(join(d, "sources.json"), "utf8"));
      f.sources[3].credibility = "E";
      writeFileSync(join(d, "sources.json"), JSON.stringify(f));
    });
    expect(() => loadDataset(dir)).toThrow(/sources\.3\.credibility/);
  });

  it("refuses a synthetic dataset that carries dishes, places or ingredients", () => {
    const dir = copyWith((d) => {
      const m = JSON.parse(readFileSync(join(d, "dataset.json"), "utf8"));
      writeFileSync(join(d, "dataset.json"), JSON.stringify({ ...m, synthetic: true }));
    });
    expect(() => loadDataset(dir)).toThrow(/may hold only/);
  });

  it("refuses a recipe line with a quantity but no unit", () => {
    const dir = copyWith((d) => {
      const p = join(d, "recipes", "ambur-mutton-biryani.json");
      const f = JSON.parse(readFileSync(p, "utf8"));
      delete f.recipe.groups[0].lines[0].unit;
      writeFileSync(p, JSON.stringify(f));
    });
    expect(() => loadDataset(dir)).toThrow(/qty and unit go together/);
  });
});
