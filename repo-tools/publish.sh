#!/usr/bin/env bash
# Publish a directory of .deb files as a signed APT repository in a rolling
# GitHub Release named "repo".
#
# Usage:
#   scripts/publish.sh /path/to/debs
#
# Requires: gh (authenticated), gpg secret key, python3, dpkg-deb.
set -euo pipefail

REPO="${REPO:-Gentoo-deepinDE/ubuntu-dde}"
SUITE="${SUITE:-resolute}"
REPO_VERSION="${REPO_VERSION:-$(cat "$ROOT/repo-tools/VERSION")}"
if [ "$SUITE" = "resolute" ] && [ -z "${TAG:-}" ]; then
	TAG="repo"
else
	TAG="${TAG:-repo-$SUITE}"
fi
KEY="${KEY:-11E38F41438658CA4937BA2D9E946C31AAF00906}"
DEB_DIR="${1:?usage: publish.sh DEB_DIR}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/repo"

rm -rf "$OUT"
mkdir -p "$OUT"
python3 "$ROOT/repo-tools/make-index.py" "$DEB_DIR" "$OUT" --key "$KEY" --suite "$SUITE" --version "$REPO_VERSION"

if ! gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
	gh release create "$TAG" --repo "$REPO" \
		--title "APT repository" \
		--notes "Rolling signed APT repository for ubuntu-deepinde."
fi

# Upload the index first, then packages, and the top-level Release last so
# clients never see an index that references a missing package.
find "$OUT" -maxdepth 1 -type f \( -name '*.deb' -o -name 'Packages' -o -name 'Packages.gz' -o -name 'Release' -o -name 'InRelease' -o -name 'Release.gpg' -o -name 'ubuntu-deepinde.gpg' -o -name 'ubuntu-deepinde.asc' \) -print0 |
	xargs -0 gh release upload "$TAG" --repo "$REPO" --clobber

echo "published $(find "$OUT" -maxdepth 1 -name '*.deb' | wc -l) packages"
