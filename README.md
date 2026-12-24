# Dishverse

*A world of flavours. A universe of recipes.*

Dishverse is a planned global recipe platform. Its core idea is to show the regional variants of one dish side by side on shared attributes, each with cited history and an original, cookable recipe.

## Current status

Research and architecture are complete; Phase 2.7, the first implementation (a biryani vertical slice), started on 23 December 2026. The application skeleton is in place (Next.js, Drizzle, tests, CI); no recipe content is published. Every phase moves forward only after explicit approval.

| Phase | Subject | Status |
|---|---|---|
| 1 | Competitor research and V1 requirements | Provisionally approved |
| 2.1 | Competitor verification | Approved, 15 December 2026 |
| 2.2 | Brand availability and identity | Approved, 18 December 2026 |
| 2.3 | Data sourcing, licensing and feasibility | Conditionally approved, 18 December 2026 |
| 2.4 | Culinary taxonomy and launch collection | Approved and closed, 22 December 2026 |
| 2.5 | Biryani culinary research | Conditionally approved for engineering, 22 December 2026 |
| 2.6 | Database architecture (with the 2.6B integrity pass) | Approved as the development baseline, 23 December 2026 |
| 2.7 | Biryani vertical slice | In progress, from 23 December 2026 |

See [ROADMAP.md](ROADMAP.md) for the full plan and [the decision log](docs/decisions/decision-log.md) for every recorded decision.

## Development

Requirements: Node.js 22.18 or newer (see `.nvmrc`) and npm.

```sh
npm ci              # install exactly what package-lock.json records
npm run dev         # http://localhost:3000
npm run check       # lint, type check, unit tests
npm run build       # production build (needs no database)
npm run test:e2e    # Playwright, desktop and mobile, with accessibility checks
```

The first time you run the end-to-end tests, install the browser with `npx playwright install chromium`.

Configuration goes in `.env.local`, which is never committed. `.env.example` holds placeholders only; `npm run check:secrets` (also in CI) fails if a real credential is ever committed. To check before every commit:
`ln -s ../../scripts/check-no-secrets.sh .git/hooks/pre-commit`.

The website reads the database only through `DATABASE_URL_WEB`, a pooled connection whose role can read the public views and nothing else (added with the migrations in step 4).

The database design tests (`npm run db:design-tests`) drop and recreate their database. They refuse to run anywhere except an isolated local or CI PostgreSQL server: see [docs/architecture/database/README.md](docs/architecture/database/README.md).

## Documentation

| Folder | Contents |
|---|---|
| [docs/product](docs/product) | The master specification |
| [docs/research](docs/research) | Phase reports 2.1 to 2.6 |
| [docs/architecture](docs/architecture) | ER diagram and the approved database design files |
| [docs/decisions](docs/decisions) | Decision log, with each decision marked approved, conditional, provisional or pending |
| [docs/policies](docs/policies) | Content, data, verification, media and repository rules |

## Principles

- Every origin claim carries a cited source, and contested claims are labelled as contested.
- Recipe text is written fresh. Outside data is used only for facts and structure.
- Only commercially usable or Dishverse-owned material enters production.
- A recipe's verification status is calculated from evidence and is never set by hand.
- No recipe is described as kitchen tested until it has been cooked and recorded.

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).

## Licence

No licence has been chosen yet. Until one is added, all rights are reserved.
