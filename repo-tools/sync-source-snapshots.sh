#!/bin/bash
# Copy build-ready source snapshots from the chroot work dir into per-package
# git trees on the host.  debian/ and build artifacts are excluded: the shared
# repos are distribution-neutral.
set -euo pipefail
D=/mnt/ubuntu/home/halcyon_rain/ppa-work
OUT=/home/halcyon_rain/repos
mkdir -p "$OUT"

# Repos whose source directory does not start with the repo name.
explicit_source() {
	case "$1" in
		lightdm-qt6) echo "lightdm-1.33.0" ;;
		*) return 1 ;;
	esac
}

find_source() {
	local p=$1 d
	if d=$(explicit_source "$p"); then
		[ -d "$D/$d" ] && { echo "$D/$d"; return 0; }
	fi
	for d in "$D/$p"-*; do
		[ -d "$d" ] || continue
		case "$d" in
			*.deb|*.ddeb|*.dsc|*.tar.*|*.changes|*.buildinfo|*-debian*) continue ;;
		esac
		echo "$d"
		return 0
	done
	return 1
}

while read -r p; do
	[ -n "$p" ] || continue
	if ! src=$(find_source "$p"); then
		echo "SKIP $p (no source dir)"
		continue
	fi
	if ! find "$src" -maxdepth 1 \( -name CMakeLists.txt -o -name meson.build \
		-o -name Cargo.toml -o -name configure.ac -o -name Makefile \
		-o -name Makefile.PL -o -name '*.pro' -o -name autogen.sh \) | grep -q .; then
		echo "SKIP $p ($src has no build system file)"
		continue
	fi
	dst="$OUT/$p"
	rm -rf "$dst"
	mkdir -p "$dst"
	rsync -a \
		--exclude 'debian/' \
		--exclude '.git/' \
		--exclude 'target/' \
		--exclude 'build/' \
		--exclude '*.deb' \
		--exclude '*.ddeb' \
		--exclude '*.dsc' \
		--exclude '*.tar.*' \
		--exclude '*.changes' \
		--exclude '*.buildinfo' \
		--exclude '*.upload' \
		--exclude '*-build-deps*' \
		"$src"/ "$dst"/
	printf 'debian/\n*.deb\n*.ddeb\ntarget/\nbuild/\n' > "$dst/.gitignore"
	echo "COPIED $p <- $src"
done < /tmp/repos-all.txt
chown -R halcyon_rain:halcyon_rain "$OUT"
echo COPY_DONE
