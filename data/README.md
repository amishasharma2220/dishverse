# Data

Versioned datasets that the editorial command line imports (`npm run dv -- import <folder>`).
Each folder has a `dataset.json` naming it, saying whether it is synthetic, and listing its files
in import order. See [docs/guides/editorial-tools.md](../docs/guides/editorial-tools.md).

| Folder | Synthetic | What it holds |
| --- | --- | --- |
| `reference` | no | Shared vocabulary for every dish |
| `research/biryani` | no | Phase 2.5 biryani research. Nothing here is assessed, verified, reviewed or published by importing it |
| `synthetic-demo` | **yes** | Invented records for building and testing the interface. Refused and hidden in production |

Recipe drafts are Dishverse's own wording. Sources are cited, never copied.
