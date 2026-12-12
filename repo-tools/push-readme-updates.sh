#!/bin/bash
# Commit and push README/metadata changes in the source snapshot repos.
set -u
OUT=/home/halcyon_rain/repos
NAME='Up-Inhalchu'
MAIL='wang2020aa@outlook.com'
while read -r p; do
	[ -n "$p" ] || continue
	d="$OUT/$p"
	[ -d "$d/.git" ] || { echo "SKIP $p"; continue; }
	cd "$d" || continue
	git add -A
	if ! git diff --cached --quiet; then
		git -c user.name="$NAME" -c user.email="$MAIL" commit -qm "doc: describe the snapshot's purpose

This tree is the shared build input for the Gentoo overlay and the Ubuntu
26.04 packaging, not the upstream project page." || echo "COMMIT_FAIL $p"
	fi
	ok=0
	for i in 1 2 3 4 5 6; do
		if git push -q origin master 2>"/tmp/pushdoc-$p.err"; then ok=1; break; fi
		sleep 8
	done
	if [ "$ok" = 1 ]; then echo "PUSHED $p"; else echo "PUSH_FAIL $p: $(tail -1 "/tmp/pushdoc-$p.err")"; fi
done < /tmp/repos-all.txt
echo DOC_PUSH_DONE
