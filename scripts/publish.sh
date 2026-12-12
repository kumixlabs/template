#!/usr/bin/env bash
set -euo pipefail

echo "🔍 Searching for packages..."

# Get all package.json files except those in node_modules
PACKAGES=$(find packages -name package.json -not -path "*/node_modules/*")

# Track packages that fail to publish so we can surface a non-zero exit at the
# end without aborting the loop early (other packages should still get a chance).
failed=()

for pkg in $PACKAGES; do
  dir=$(dirname "$pkg")

  echo "📦 Publishing: $dir"

  (
    cd "$dir"

    # Skip if private: true
    if grep -q '"private": *true' package.json; then
      echo "⏭ Skipping private package: $dir"
      exit 0
    fi

    # Skip if this exact version is already on the registry (checked by version,
    # not the `latest` dist-tag). `npm view` returns non-zero when it is not
    # published yet, so a missing package correctly proceeds to publish. This
    # makes the script idempotent: re-running after a partial publish won't 403.
    pkg_name=$(node -p "require('./package.json').name")
    local_version=$(node -p "require('./package.json').version")
    published_version=$(npm view "$pkg_name@$local_version" version 2>/dev/null || echo "")

    if [ -n "$published_version" ]; then
      echo "⏭ Skipping $pkg_name: v$local_version already published"
      exit 0
    fi

    bun publish
  ) || failed+=("$dir")
done

if [ ${#failed[@]} -gt 0 ]; then
  echo "❌ Publishing failed for:" >&2
  printf '  - %s\n' "${failed[@]}" >&2
  exit 1
fi

# Only tag once every package is actually on the registry.
echo "🏷 Creating tag(s) with Changesets..."
bunx changeset git-tag

echo "✅ Done!"
