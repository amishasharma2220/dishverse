# Architecture

Status: the Phase 2.6B database design is the approved development baseline (23 December 2026).

| File | What it is |
|---|---|
| [erd.md](erd.md) | Entity relationship diagram: domain overview and the complete 52-table diagram |
| [database/](database/) | The approved Phase 2.6B design files: SQL, Drizzle schema, migration ownership, tests and their recorded results |
| [../research/phase-2.6-database-architecture.md](../research/phase-2.6-database-architecture.md) | The Phase 2.6 and 2.6B architecture report |

These files are the design reference. The executable, version-controlled migrations are built
from them in Phase 2.7, following [database/MIGRATIONS.md](database/MIGRATIONS.md), and will live
with the application code.
