#!/bin/bash
# Parallel uploader for the remaining release assets, followed by a
# consistent signed index rebuild.  Meant for a fast link.
set -u
DIR=/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out
REPO=Gentoo-deepinDE/ubuntu-dde
TAG=repo
LOG=/tmp/fast-upload.log
: > "$LOG"
TOKEN=$(gh auth token)
U=$(gh api "repos/$REPO/releases/tags/$TAG" -q .upload_url | sed 's/{.*//')
gh api "repos/$REPO/releases/tags/$TAG" -q '.assets[].name' > /tmp/have-assets.txt
python3 - <<'PY' > /tmp/missing-debs.txt
import os
base='/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out'
have=set(open('/tmp/have-assets.txt').read().split())
for f in sorted(os.listdir(base)):
    if f.endswith('.deb') and f not in have:
        print(f)
PY
echo "missing $(wc -l < /tmp/missing-debs.txt)" >> "$LOG"

upload_one() {
	local f=$1 i code
	for i in $(seq 1 12); do
		curl -4 -sS --connect-timeout 20 --max-time 1800 \
			-X POST -H "Authorization: Bearer $TOKEN" \
			-H "Content-Type: application/octet-stream" \
			--data-binary @"$DIR/$f" "$U?name=$f" -o /dev/null \
			-w '%{http_code} %{size_upload} %{speed_upload}\n' \
			>> "/tmp/fast-$f.log" 2>&1
		code=$(tail -1 "/tmp/fast-$f.log" | awk '{print $1}')
		[ "$code" = 201 ] && { echo "OK $f" >> "$LOG"; return 0; }
		sleep $(( i * 5 ))
	done
	echo "FAIL $f" >> "$LOG"
}
export -f upload_one
export TOKEN U DIR LOG
xargs -P 6 -I{} bash -c 'upload_one "$@"' _ {} < /tmp/missing-debs.txt

echo "FINALIZE $(date +%H:%M:%S)" >> "$LOG"
gh api "repos/$REPO/releases/tags/$TAG" -q '.assets[].name' > /tmp/have-assets.txt
python3 - <<'PY' >> "$LOG" 2>&1
import os,shutil
base='/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out'
have=set(open('/tmp/have-assets.txt').read().split())
out='/mnt/ubuntu/home/halcyon_rain/ppa-work/repo-consistent'
shutil.rmtree(out,ignore_errors=True); os.makedirs(out)
n=0
for f in os.listdir(base):
    if f.endswith('.deb') and f in have:
        shutil.copy2(os.path.join(base,f),os.path.join(out,f)); n+=1
print('index input',n)
PY
python3 /home/halcyon_rain/.cache/treework/root.py \
	'arch-chroot /mnt/ubuntu /bin/bash -c "cd /home/halcyon_rain/ppa-work && rm -rf publish-consistent && python3 make-index.py /home/halcyon_rain/ppa-work/repo-consistent /home/halcyon_rain/ppa-work/publish-consistent --suite resolute --version 26.04 && chown -R halcyon_rain:halcyon_rain /home/halcyon_rain/ppa-work/publish-consistent"' >> "$LOG" 2>&1
cd /mnt/ubuntu/home/halcyon_rain/ppa-work/publish-consistent || exit 1
KEY=11E38F41438658CA4937BA2D9E946C31AAF00906
gpg --batch --yes --pinentry-mode loopback --passphrase '' --default-key $KEY --clearsign -o InRelease Release
gpg --batch --yes --pinentry-mode loopback --passphrase '' --default-key $KEY -abs -o Release.gpg Release
gpg --batch --yes --pinentry-mode loopback --passphrase '' --default-key $KEY --export --armor > ubuntu-deepinde.asc
gpg --batch --yes --pinentry-mode loopback --passphrase '' --default-key $KEY --export > ubuntu-deepinde.gpg
for meta in Packages Packages.gz ubuntu-deepinde.asc ubuntu-deepinde.gpg Release.gpg Release InRelease; do
	for i in 1 2 3 4 5 6; do
		gh release upload "$TAG" --repo "$REPO" --clobber "$meta" >/dev/null 2>&1 && { echo "META_OK $meta" >> "$LOG"; break; }
		sleep 5
	done
done
echo "FAST_DONE $(date +%H:%M:%S)" >> "$LOG"
