#!/usr/bin/env bash
# Upload every .deb to the GitHub Release "26.04" of the source-package repo
# that carries its shared source snapshot.
#
# Usage: repo-tools/publish-assets.sh /path/to/debs
#
# The flat APT index still lives in Gentoo-deepinDE/ubuntu-dde release "repo";
# these per-package release assets are mirrors so each package repo is
# self-contained.
set -euo pipefail

ORG="${ORG:-Gentoo-deepinDE}"
TAG="${TAG:-26.04}"
DEB_DIR="${1:?usage: publish-assets.sh DEB_DIR}"
DRY_RUN="${DRY_RUN:-0}"

[ -d "$DEB_DIR" ] || { echo "no such directory: $DEB_DIR" >&2; exit 1; }

declare -A SOURCE_OF_DEB=()
for deb in "$DEB_DIR"/*.deb; do
	[ -e "$deb" ] || continue
	src="$(dpkg-deb -f "$deb" Source 2>/dev/null || true)"
	if [ -z "$src" ]; then
		src="$(dpkg-deb -f "$deb" Package)"
	fi
	src="${src%% (*}"
	SOURCE_OF_DEB["$deb"]="$src"
done

mapfile -t SOURCES < <(printf '%s\n' "${SOURCE_OF_DEB[@]}" | sort -u)

for src in "${SOURCES[@]}"; do
	echo "== $src"
	if ! gh repo view "$ORG/$src" >/dev/null 2>&1; then
		echo "   repo $ORG/$src does not exist, skipping"
		continue
	fi
	if ! gh release view "$TAG" --repo "$ORG/$src" >/dev/null 2>&1; then
		echo "   creating release $TAG"
		[ "$DRY_RUN" = "1" ] || gh release create "$TAG" --repo "$ORG/$src" \
			--title "DDE packages for Ubuntu 26.04" \
			--notes "Binary packages built from this source snapshot."
	fi
	for deb in "${!SOURCE_OF_DEB[@]}"; do
		[ "${SOURCE_OF_DEB[$deb]}" = "$src" ] || continue
		echo "   upload $(basename "$deb")"
		[ "$DRY_RUN" = "1" ] || gh release upload "$TAG" --repo "$ORG/$src" \
			--clobber "$deb"
	done
done
