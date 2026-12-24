# Roadmap

Each phase starts only after the previous one is approved. Dates are when a decision was recorded, not targets.

## Research and planning

| Phase | Scope | Status | Report |
|---|---|---|---|
| 1 | Competitor research and V1 requirements | Provisionally approved | [Master specification](docs/product/master-specification.md) |
| 2.1 | Hands-on competitor verification | Approved, 15 December 2026 | [Phase 2.1](docs/research/phase-2.1-competitor-verification.md) |
| 2.2 | Domains, trademark search, existing products with the name | Approved, 18 December 2026 | [Phase 2.2](docs/research/phase-2.2-brand-availability.md) |
| 2.3 | Data sources, licences, coverage, cost, Indian copyright position | Conditionally approved, 18 December 2026 | [Phase 2.3](docs/research/phase-2.3-data-sourcing-licensing.md) |
| 2.4 | Culinary taxonomy and launch collection | Approved and closed, 22 December 2026 | [Phase 2.4](docs/research/phase-2.4-culinary-taxonomy.md) |
| 2.5 | Biryani research: up to six regional variants | Conditionally approved for engineering, 22 December 2026; publication requirements carried forward | [Phase 2.5](docs/research/phase-2.5-biryani-research.md) |
| 2.6 | Database architecture: ER diagram, schema, constraints, indexes, migrations (2.6B integrity pass included) | Approved as the development baseline, 23 December 2026 | [Phase 2.6](docs/research/phase-2.6-database-architecture.md), [architecture](docs/architecture) |

## Implementation

| Phase | Scope | Status |
|---|---|---|
| 2.7 | Biryani vertical slice: repository foundation, development database, application, migrations, editorial tools, pages, search, comparison, map, cooking mode, tests | In progress from 23 December 2026, in milestones that are each reviewed |

Phase 2.7 milestones:

1. Repository foundation and environment checks (done 23 December 2026)
2. Development database on a disposable Neon branch (done 24 December 2026: all Neon checks passed)
3. Application set-up: Next.js, Tailwind, Drizzle, ESLint, Vitest, Playwright, CI (done 24 December 2026)
4. Executable migrations, the Phase 2.7 evidence and publication rules, and the full test suite in CI (done 24 December 2026)
5. Editorial command-line tools and the six biryani research records (all recipes at Draft) (in review)
6. The vertical slice pages
7. Testing and measured performance

## Content plan

- **Initial collection:** 10 dishes, provisionally approved on 22 December 2026. Public release only once every gate passes.
- **Editorial backlog:** 30 dishes, approved on 22 December 2026 as a working backlog, not a launch commitment.

## Before public launch

These checks are mandatory and have not been done yet:

- Trademark search with IP India.
- Recheck of the US DASHVERSE trademark application.
- Purchase of the dishverse.app domain (chosen, not bought).
- Cultural review for each published variant.
- Kitchen testing for any recipe shown as kitchen tested.
- A full read of every source behind a published claim.
- Community review of Memoni biryani before it can appear publicly.
