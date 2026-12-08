#!/usr/bin/env bash
# Usage: check-publish.sh <pom version>. Reads GITHUB_REF_TYPE, GITHUB_REF_NAME and GITHUB_SHA.
set -euo pipefail

version="$1"
echo "pom version: $version"

fail() {
  echo "::error::$1"
  exit 1
}

if [ "$GITHUB_REF_TYPE" = "tag" ] && [ "$GITHUB_REF_NAME" != "v$version" ]; then
  fail "Tag $GITHUB_REF_NAME does not match pom version $version (expected v$version)"
fi

if [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+-rc\.[0-9]+$ ]]; then
  echo "Release candidate $version: allowed from any branch"
  exit 0
fi

if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  fail "Only X.Y.Z and X.Y.Z-rc.N versions are published, got $version"
fi

if [ "$GITHUB_REF_TYPE" = "branch" ] && [ "$GITHUB_REF_NAME" != "akit-main" ]; then
  fail "Release $version is published only from akit-main, not $GITHUB_REF_NAME"
fi

git fetch --no-tags origin akit-main
if ! grep -qx "$GITHUB_SHA" < <(git rev-list --first-parent origin/akit-main); then
  fail "Release $version: commit $GITHUB_SHA is not on the first-parent history of akit-main"
fi
echo "Release $version from akit-main"
