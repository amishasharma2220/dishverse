#!/usr/bin/env bash
# Fails if a tracked (or, with --staged, a staged) file contains something that looks like a real
# credential: a Neon password, or a postgres:// URL with a password that is not a placeholder.
# Use in CI, and as a pre-commit hook:  ln -s ../../scripts/check-no-secrets.sh .git/hooks/pre-commit
# Prints file names and line numbers only, never the matching text.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
MODE=${1:-}
if [ "$MODE" = "--staged" ] || [ "$(basename "$0")" = "pre-commit" ]; then
  FILES=$(git diff --cached --name-only --diff-filter=ACM)
  show() { git show ":$1"; }
else
  FILES=$(git ls-files)
  show() { cat "$1"; }
fi
found=0
for f in $FILES; do
  case "$f" in package-lock.json|*.png|*.ico|*.jpg|*.svg|*.woff2) continue ;; esac
  lines=$(show "$f" 2>/dev/null | grep -nE 'npg_[A-Za-z0-9]{8,}|postgres(ql)?://[^:/@[:space:]]+:[^@[:space:]]+@' \
           | grep -vE 'postgres(ql)?://[^:/@]*:(PASSWORD|password|secret|dv-ci-only|p|x)@' \
           | grep -vE '@(ep-)?EXAMPLE|example\.invalid' | cut -d: -f1 | tr '\n' ' ' || true)
  if [ -n "$lines" ]; then echo "possible credential in $f (line ${lines% })"; found=1; fi
done
if [ $found -ne 0 ]; then
  echo "Refusing: remove the credential, keep real values only in .env.local (git-ignored)."; exit 1
fi
echo "no credentials found"
