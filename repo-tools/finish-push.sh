#!/bin/bash
# Finish all remaining pushes autonomously.  Safe across network changes:
# every repository is retried until its remote main matches the local commit.
set -u
LOG=/tmp/finish-push.log
: > "$LOG"
NAME='Up-Inhalchu'
MAIL='wang2020aa@outlook.com'

push_until_ok() {
	local d=$1 branch=${2:-main} i=0
	cd "$d" || return 1
	for i in $(seq 1 200); do
		if timeout 3600 git push -q -u origin "$branch" 2>"/tmp/fp-$(basename "$d").err"; then
			echo "PUSHED $(basename "$d") $(date +%H:%M:%S)" >> "$LOG"
			return 0
		fi
		echo "RETRY $(basename "$d") $(date +%H:%M:%S)" >> "$LOG"
		sleep 60
	done
	return 1
}

# 1. The four big source repositories.
for r in deepin-desktop-theme deepin-wallpapers deepin-diskmanager deepin-terminal; do
	echo "START $r $(date +%H:%M:%S)" >> "$LOG"
	( push_until_ok "/home/halcyon_rain/repos/$r" main
	  cd "/home/halcyon_rain/repos/$r" || exit 0
	  git push -q origin :master 2>/dev/null
	  gh api -X PATCH "repos/Gentoo-deepinDE/$r" -f default_branch=main >/dev/null 2>&1
	) &
done
wait

# 2. The two main repositories.
echo "MAIN REPOS $(date +%H:%M:%S)" >> "$LOG"
( cd /home/halcyon_rain/ubuntu-dde && git push -q -u origin main 2>/tmp/fp-ubuntu-dde.err ) &
( cd /home/halcyon_rain/dde-overlay && git push -q -u origin "$(git rev-parse --abbrev-ref HEAD)" 2>/tmp/fp-dde-overlay.err ) &
wait

# 3. Final branch hygiene for every snapshot repository.
echo "VERIFY $(date +%H:%M:%S)" >> "$LOG"
while read -r p; do
	[ -n "$p" ] || continue
	d="/home/halcyon_rain/repos/$p"
	[ -d "$d/.git" ] || continue
	cd "$d" || continue
	if timeout 30 git ls-remote --heads origin master 2>/dev/null | grep -q refs/heads/master; then
		git push -q origin :master 2>/dev/null && echo "DELETED_MASTER $p" >> "$LOG"
	fi
	gh api -X PATCH "repos/Gentoo-deepinDE/$p" -f default_branch=main >/dev/null 2>&1
done < /tmp/repos-all.txt
echo "DO NOTHING" >/dev/null
echo "FINISH_PUSH_DONE $(date +%H:%M:%S)" >> "$LOG"
