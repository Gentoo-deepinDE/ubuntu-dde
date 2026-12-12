#!/bin/bash
# Commit and push the source snapshots prepared under ~/repos.
set -u
OUT=/home/halcyon_rain/repos
NAME='Up-Inhalchu'
MAIL='wang2020aa@outlook.com'
while read -r p; do
	[ -n "$p" ] || continue
	d="$OUT/$p"
	[ -d "$d" ] || { echo "SKIP $p"; continue; }
	cd "$d" || continue
	if [ ! -d .git ]; then
		git init -q -b master
		git add -A
		git -c user.name="$NAME" -c user.email="$MAIL" commit -qm "Import $p source snapshot

Shared build-ready snapshot used by Gentoo dde-overlay and Ubuntu
ubuntu-dde.  Debian packaging lives in ubuntu-dde/packages/$p." || {
			echo "COMMIT_FAIL $p"; continue; }
		git remote add origin "https://github.com/Gentoo-deepinDE/$p.git"
	fi
	ok=0
	for i in 1 2 3 4 5; do
		if git push -q -u origin master 2>"/tmp/push-$p.err"; then
			ok=1; break
		fi
		sleep 10
	done
	if [ "$ok" = 1 ]; then
		echo "PUSHED $p"
	else
		echo "PUSH_FAIL $p: $(tail -1 "/tmp/push-$p.err")"
	fi
done < /tmp/repos-all.txt
echo PUSH_DONE
