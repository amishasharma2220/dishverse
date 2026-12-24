// Dishverse editorial command line. Run with: npm run dv -- <command> (see `npm run dv -- help`).
import { parseArgs } from "node:util";
import { CliError, connect } from "./db.mts";
import { loadDataset } from "./datasets.mts";
import { commands, type Args } from "./commands.mts";
import { print } from "./output.mts";

const options = {
  editor: { type: "string" }, "dry-run": { type: "boolean" }, yes: { type: "boolean" }, status: { type: "string" }, "read-status": { type: "string" },
  credibility: { type: "string" }, url: { type: "string" }, variant: { type: "string" }, confidence: { type: "string" }, rationale: { type: "string" },
  historical: { type: "string" }, note: { type: "string" }, version: { type: "string" }, step: { type: "string" }, outcome: { type: "string" },
  checklist: { type: "string" }, "kitchen-log": { type: "string" }, "self-review": { type: "boolean" }, reason: { type: "string" },
  "with-parents": { type: "boolean" }, "with-characteristics": { type: "boolean" }, "with-variant": { type: "boolean" }, help: { type: "boolean" },
} as const;

function help() {
  print("Dishverse editorial tools. Usage: npm run dv -- <command> [options]\n");
  print("Connects with DATABASE_URL_EDITOR (the dv_editor_cli login). Commands that change records need --editor \"<name>\"");
  print("or DISHVERSE_EDITOR. Nothing here can lock, verify or publish without the database's own rules agreeing.\n");
  print("  validate <dataset folder>               check a dataset's files without connecting to a database");
  for (const c of Object.values(commands)) print("  " + c.help);
}

export async function main(argv: string[]): Promise<number> {
  let parsed;
  try {
    parsed = parseArgs({ args: argv, options, allowPositionals: true, strict: true });
  } catch (e) {
    print(`error: ${(e as Error).message}`);
    return 2;
  }
  const words = parsed.positionals;
  if (parsed.values.help || words.length === 0 || words[0] === "help") {
    help();
    return 0;
  }
  if (words[0] === "validate") {
    try {
      const ds = loadDataset(words[1] ?? ".");
      print(`${ds.name}${ds.synthetic ? " [synthetic]" : ""}: valid (${ds.sources.reduce((n, f) => n + f.sources.length, 0)} sources, ` +
        `${ds.claims.reduce((n, f) => n + f.claims.length, 0)} claims, ${ds.recipes.length} recipes). Not checked against a database.`);
      return 0;
    } catch (e) {
      if (e instanceof CliError) { print(`error: ${e.message}`); return 1; }
      throw e;
    }
  }
  const name = commands[`${words[0]} ${words[1]}`] ? `${words[0]} ${words[1]}` : words[0];
  const command = commands[name];
  if (!command) {
    print(`error: unknown command "${words.slice(0, 2).join(" ")}". Run: npm run dv -- help`);
    return 2;
  }
  const args: Args = { positionals: words.slice(name.split(" ").length), values: parsed.values };
  let session;
  try {
    session = await connect();
    await command.run(session, args);
    return 0;
  } catch (e) {
    if (e instanceof CliError) print(`error: ${e.message}`);
    else if (e && typeof e === "object" && "code" in e) print(`refused by the database: ${(e as unknown as Error).message}`);
    else throw e;
    return 1;
  } finally {
    await session?.db.end();
  }
}

if (import.meta.url === `file://${process.argv[1]}`) {
  main(process.argv.slice(2)).then((code) => { process.exitCode = code; });
}
