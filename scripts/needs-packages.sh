#!/usr/bin/env bash
# Reads changed file paths, one per line, and prints whether the third-party apps must be built.
# A file this script doesn't know builds them, so a new build input is never skipped.
set -euo pipefail

needed=false
while IFS= read -r file; do
  case "$file" in
    # In no build: docs, the website, repository settings and the publishing of finished bundles.
    README.md | packages/README.md | LICENSE | .gitignore) continue ;;
    apps.json | assets/* | static/* | templates/*) continue ;;
    .github/renovate.json | .github/actionlint.yaml) continue ;;
    .github/workflows/cloudflare-cache.yml | .github/workflows/health.yml) continue ;;
    .github/workflows/publish.yml | .github/workflows/site.yml) continue ;;
    scripts/check-live.sh | scripts/publish.sh | scripts/refresh-site.sh) continue ;;
    scripts/render-site.sh | scripts/resolve-request.sh | scripts/verify-repository.sh) continue ;;
    scripts/lib/publish-common.sh | tests/test-publishing.sh | tests/test-scripts.sh) continue ;;
  esac
  needed=true
done
echo "$needed"
