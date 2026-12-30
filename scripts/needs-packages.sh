#!/usr/bin/env bash
# Reads changed file paths, one per line, and prints whether the third-party apps must be built.
# A file this script doesn't know builds them, so a new build input is never skipped.
set -euo pipefail

needed=false
while IFS= read -r file; do
  case "$file" in
    # In no build: docs, the website, repository settings and the publishing of finished bundles.
    README.md | LICENSE | .gitignore | apps.json | assets/* | static/* | templates/*) ;;
    .github/renovate.json | .github/actionlint.yaml) ;;
    .github/workflows/cloudflare-cache.yml | .github/workflows/health.yml) ;;
    .github/workflows/publish.yml | .github/workflows/site.yml) ;;
    scripts/check-live.sh | scripts/publish.sh | scripts/refresh-site.sh) ;;
    scripts/render-site.sh | scripts/resolve-request.sh | scripts/verify-repository.sh) ;;
    scripts/lib/publish-common.sh | tests/test-publishing.sh | tests/test-scripts.sh) ;;
    *) needed=true ;;
  esac
done
echo "$needed"
