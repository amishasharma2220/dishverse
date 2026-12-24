# Editorial tools

The editorial command line is how research becomes database records and how a recipe moves from
Draft towards publication. Run it from the repository folder:

```sh
npm run dv -- help
npm run dv -- <command> [options]
```

## How it is restricted

- It connects only with `DATABASE_URL_EDITOR`, the `dv_editor_cli` login. It refuses to run as a
  superuser, the owner or migration login, or the website's read-only login.
- Every change goes through the database's own rules. The tools cannot skip a step: if the
  database refuses (an unassessed claim, a source not read in full, a missing cultural review), the
  command stops and prints the reason.
- Commands that change records record who made the change. Name yourself with
  `--editor "Amisha"`, or set `DISHVERSE_EDITOR=Amisha` in `.env.local`.
- Publishing and withdrawing need `--yes`.
- Connection strings are never printed, not even in error messages.

## Data folders

| Folder | What it holds |
| --- | --- |
| `data/reference` | Shared vocabulary: units, licences, preparation states, techniques, equipment |
| `data/research/biryani` | The Phase 2.5 research: dish, variants, places, 61 sources, 50 claims, ingredient dictionary, characteristics, six recipe drafts |
| `data/synthetic-demo` | **Synthetic** records for building and testing the interface. Never real content |

Each folder has a `dataset.json` that names it, says whether it is synthetic, and lists its files
in import order.

## Importing

```sh
npm run dv -- validate data/research/biryani           # checks the files; needs no database
npm run dv -- import data/reference
npm run dv -- import data/research/biryani --dry-run   # checks against the database, saves nothing
npm run dv -- import data/research/biryani
```

An import only creates what is missing. It never overwrites a record, so your later work (reading
a source, assessing a claim) is never undone by importing again. If a file and the database
disagree, the import lists the difference and leaves the database as it is.

An import never assesses a claim, marks a source read, locks, verifies, approves or publishes
anything. Recipes arrive as unlocked Draft version 1. A synthetic dataset is refused in a
production database.

## From Draft to live

Every step below is checked by the database. For a real recipe, these steps happen only after
the work they record has actually been done.

1. **Read each source in full**, then record it:
   `npm run dv -- source read S08 --status read_in_full`
2. **Assess each claim** with a written rationale:
   `npm run dv -- claim assess C20 --status verified --confidence high --rationale "..."`
   `npm run dv -- claim proposals data/research/biryani` compares the research's proposed
   statuses with your assessments.
3. **Check the draft**: `npm run dv -- draft check thalassery-chicken-biryani` lists what still
   stops locking or Source verified.
4. **Lock** the version (it can no longer be edited): `npm run dv -- lock <recipe>`
5. **Source verified**: `npm run dv -- verify <recipe> --step source_verified --outcome passed --note "..."`
   The database accepts this only if every characteristic claim is Verified with two independent
   credible sources and no exception.
6. **Editorial review** with the completed checklist (a JSON file with the seven checks and your
   notes): `npm run dv -- verify <recipe> --step editorial_reviewed --outcome passed --note "..." --checklist review.json`
7. **Approve the claims** the page will show: `npm run dv -- claim approve C20 --with-characteristics`
8. **Cultural review**: a real recipe of a regional variant goes live only while the variant's
   latest cultural review endorses it.
9. **Publish**: `npm run dv -- publish <recipe> --reason "..." --with-parents --yes`

To take a recipe down: `npm run dv -- withdraw <recipe> --reason "..." --yes`

## The synthetic demo

`scripts/demo/publish-synthetic-demo.sh` imports `data/synthetic-demo` and publishes its three
recipes by running the steps above through the command line, as the editor
"Demo editor (synthetic)". It runs only on a development or test database. Publishing a demo
recipe also publishes the real biryani dish and variant records it belongs to, in that database
only, so the pages have something to show. Every synthetic record carries a synthetic label, and
a production database refuses and hides all of them.

## Tests

`npm run db:cli-test` runs the command line end to end on a throwaway database (48 checks), with
the same safety guard as `npm run db:test`. CI runs both.
