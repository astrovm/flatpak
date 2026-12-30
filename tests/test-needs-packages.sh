#!/usr/bin/env bash
# Tests needs-packages.sh.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

# expect ANSWER FILE...
expect()
{
  local expected=$1 answer
  shift
  answer=$(if (($#)); then printf '%s\n' "$@"; fi | scripts/needs-packages.sh)
  if [ "$answer" != "$expected" ]; then
    echo "got $answer instead of $expected for: $*" >&2
    exit 1
  fi
}

# The tracked files, with accents as they are.
files()
{
  git -c core.quotePath=false ls-files -- "$@"
}

# Every file either can change an app or is listed here as one that cannot.
ignored=(README.md packages/README.md LICENSE .gitignore apps.json
  .github/renovate.json .github/actionlint.yaml
  .github/workflows/cloudflare-cache.yml .github/workflows/health.yml
  .github/workflows/publish.yml .github/workflows/site.yml scripts/check-live.sh
  scripts/publish.sh scripts/refresh-site.sh scripts/render-site.sh scripts/resolve-request.sh
  scripts/verify-repository.sh scripts/lib/publish-common.sh tests/test-publishing.sh
  tests/test-scripts.sh)
while IFS= read -r file; do ignored+=("$file"); done < <(files assets static templates)
for file in "${ignored[@]}"; do
  if [ ! -f "$file" ]; then
    echo "$file is gone, so remove it from needs-packages.sh" >&2
    exit 1
  fi
  expect false "$file"
done
expect false "${ignored[@]}"
while IFS= read -r file; do
  [[ " ${ignored[*]} " == *" $file "* ]] || expect true "$file"
done < <(files)

# What the recipes install, and what builds them.
while IFS= read -r file; do
  expect true "$(realpath --relative-to="$root" "$file")"
done < <(for manifest in packages/*/*.json; do
  jq -r --arg folder "${manifest%/*}" \
    '.. | objects | select(.type? == "file" and has("path")) | "\($folder)/\(.path)"' "$manifest"
done)
expect true .github/workflows/build-packages.yml
expect true scripts/update-packages.sh

expect false
expect true a-new-file
expect true README.md packages/catalog.json
expect true packages/catalog.json README.md
expect true more/README.md
expect true README.md.sh
printf '%s\n' 'ok - only changes that can reach a third-party app build them'
