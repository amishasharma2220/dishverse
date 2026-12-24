#!/usr/bin/env bash
# Publishes the SYNTHETIC interface demo through the editorial command line, step by step, exactly as an
# editor would: import, assess and approve the invented claims, lock, verify, review and publish.
# Development and test databases only: the database refuses synthetic content in production.
# Uses DATABASE_URL_EDITOR (the dv_editor_cli login), never the migration or web connection.
set -euo pipefail
cd "$(dirname "$0")/../.."
export DISHVERSE_EDITOR="Demo editor (synthetic)"
dv() { npm run --silent dv -- "$@" 2> >(grep -v '\.env\.local not found' >&2); }

status=$(dv status); env=${status%%$'\n'*}
echo "$env"
case "$env" in *"environment: development"*|*"environment: test"*) ;; *) echo "REFUSED: run the synthetic demo only on a development or test database"; exit 64 ;; esac

editors=$(dv editor list)
grep -q "Demo editor (synthetic)" <<<"$editors" || dv editor add "Demo editor (synthetic)"
dv import data/synthetic-demo

assess() { dv claim assess "$1" --status "$2" --confidence medium --rationale "Synthetic demo assessment for interface testing only; the sources are invented."; }
for c in C90001 C90002 C90003 C90004 C90005 C90007 C90008 C90009; do assess $c verified; dv claim approve $c --with-characteristics; done
assess C90006 disputed
dv claim approve C90006 --with-characteristics --note "Synthetic demo: sources disagree"

for r in synthetic-demo-hyderabadi synthetic-demo-kolkata synthetic-demo-thalassery; do
  dv lock $r
  dv verify $r --step source_verified --outcome passed --note "Synthetic demo: invented evidence checked for testing"
  dv verify $r --step editorial_reviewed --outcome passed --self-review --note "Synthetic demo review for testing" \
     --checklist data/synthetic-demo/editorial-checklist.synthetic.json
  dv publish $r --reason "Synthetic interface demo" --with-parents --yes
done
dv draft list
