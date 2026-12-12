#!/bin/bash
# Push every source snapshot on `main`, remove leftover `master` branches and
# make `main` the default branch.  Skips repositories whose remote main
# already matches the local commit.
set -u
OUT=/home/halcyon_rain/repos
NAME='Up-Inhalchu'
MAIL='wang2020aa@outlook.com'
LOG=/tmp/final-push.log
: > "$LOG"

list_repos() {
	for d in "$OUT"/*/; do
		p=$(basename "$d")
		printf '%s %s\n' "$(du -sm "$d" 2>/dev/null | cut -f1)" "$p"
	done | sort -n | awk '{print $2}'
}

push_repo() {
	local p=$1 d="$OUT/$1" i ok=0 local_sha remote_sha
	cd "$d" || { echo "NODIR $p" >> "$LOG"; return 1; }
	[ -d .git ] || git init -q -b main
	git config http.postBuffer 524288000
	git config http.version HTTP/1.1
	git branch -M main 2>/dev/null || true
	git add -A
	if ! git diff --cached --quiet; then
		git -c user.name="$NAME" -c user.email="$MAIL" commit -qm "Import $p source snapshot

Shared build-ready snapshot used by the Gentoo overlay and the Ubuntu
26.04 packaging.  Debian packaging lives in ubuntu-dde/packages/$p." \
			|| { echo "COMMIT_FAIL $p" >> "$LOG"; return 1; }
	fi
	local_sha=$(git rev-parse HEAD)
	remote_sha=$(timeout 60 git ls-remote origin refs/heads/main 2>/dev/null | awk '{print $1}')
	if [ "$local_sha" = "$remote_sha" ]; then
		echo "UPTODATE $p" >> "$LOG"
	else
		git remote remove origin 2>/dev/null
		git remote add origin "https://github.com/Gentoo-deepinDE/$p.git"
		for i in $(seq 1 12); do
			if timeout 600 git push -q -u origin main 2>"/tmp/push-$p.err"; then ok=1; break; fi
			sleep $(( i < 6 ? i * 5 : 45 ))
		done
		if [ "$ok" != 1 ]; then
			echo "PUSH_FAIL $p: $(tail -1 "/tmp/push-$p.err")" >> "$LOG"
			return 1
		fi
		echo "PUSHED $p" >> "$LOG"
	fi
	if timeout 30 git ls-remote --heads origin master 2>/dev/null | grep -q refs/heads/master; then
		for i in 1 2 3; do
			git push -q origin :master 2>/dev/null && { echo "DELETED_MASTER $p" >> "$LOG"; break; }
			sleep 5
		done
	fi
	for i in 1 2 3; do
		gh api -X PATCH "repos/Gentoo-deepinDE/$p" -f default_branch=main >/dev/null 2>&1 \
			&& { echo "DEFAULT_MAIN $p" >> "$LOG"; break; }
		sleep 5
	done
}

for p in $(list_repos); do
	echo "START $p $(date +%H:%M:%S)" >> "$LOG"
	push_repo "$p"
	echo "END $p $(date +%H:%M:%S)" >> "$LOG"
done
echo "FINAL_PUSH_DONE $(date +%H:%M:%S)" >> "$LOG"
