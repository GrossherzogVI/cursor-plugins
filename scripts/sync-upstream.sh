#!/usr/bin/env bash
# Merge cursor/plugins main into this fork on a sync branch, regenerate the Claude Code tree and run the checks.
# It stops before pushing. AGENTS.md › Sync with upstream explains the steps around it.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [ -n "$(git status --porcelain)" ]; then
  echo "The working tree has changes. Commit or stash them first." >&2
  exit 1
fi
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream https://github.com/cursor/plugins.git
git fetch -q origin main
git fetch -q upstream main

# A rerun after a hand-resolved conflict continues on the same sync branch.
if [[ "$(git branch --show-current)" != sync/upstream-* ]]; then
  git switch -q -c "sync/upstream-$(date +%Y-%m-%d-%H%M)" origin/main
fi

if ! git merge -q --no-edit upstream/main; then
  manual=$(git diff --name-only --diff-filter=U | grep -v '^harness/pstack/' || true)
  if [ -n "$manual" ]; then
    echo "Resolve these conflicts by hand and keep the fork's changes:" >&2
    echo "$manual" >&2
    echo "Then run: git add -A && git commit --no-edit && scripts/sync-upstream.sh" >&2
    exit 1
  fi
  # Every pstack release conflicts in the generated manifests. The generator rewrites the tree from the merged sources.
  node scripts/generate-pstack-harness-trees.mjs
  git add -A harness/pstack
  git commit -q --no-edit
fi

node scripts/generate-pstack-harness-trees.mjs
if [ -n "$(git status --porcelain harness/pstack)" ]; then
  git add -A harness/pstack
  git commit -q -m "chore(pstack): regenerate the Claude Code tree"
fi

node -e 'require.resolve("ajv"); require.resolve("ajv-formats")' 2>/dev/null ||
  npm install --silent --no-save --no-package-lock ajv ajv-formats
node scripts/validate-plugins.mjs
node scripts/generate-pstack-harness-trees.mjs --check
node scripts/check-pstack-docs.mjs

echo
echo "pstack changes this sync brings, against the fork's main:"
git diff --stat origin/main -- pstack
echo
echo "Read them:  git diff origin/main -- pstack"
echo "Publish:    git push origin HEAD:main"
