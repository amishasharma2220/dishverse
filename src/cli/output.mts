// Plain-text output for the editorial command line.
// A closed pipe (for example `npm run dv -- source list | head`) ends output quietly instead of crashing.
process.stdout.on("error", (e: NodeJS.ErrnoException) => {
  if (e.code === "EPIPE") process.exit(0);
  throw e;
});
export function print(text: string) {
  process.stdout.write(text + "\n");
}

function cell(v: unknown): string {
  if (v === null || v === undefined) return "";
  if (v instanceof Date) return v.toISOString().replace("T", " ").slice(0, 16);
  return String(v).replace(/\s+/g, " ");
}

export function table(rows: Record<string, unknown>[]) {
  if (rows.length === 0) {
    print("(none)");
    return;
  }
  const cols = Object.keys(rows[0]);
  const width = cols.map((c) => Math.min(70, Math.max(c.length, ...rows.map((r) => cell(r[c]).length))));
  const line = (vals: string[]) => vals.map((v, i) => (v.length > width[i] ? v.slice(0, width[i] - 1) + "…" : v.padEnd(width[i]))).join("  ").trimEnd();
  print(line(cols));
  print(line(width.map((w) => "-".repeat(w))));
  for (const r of rows) print(line(cols.map((c) => cell(r[c]))));
}
