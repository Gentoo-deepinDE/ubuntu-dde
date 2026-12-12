#!/bin/bash
# Upload every remaining release asset with retries.  GitHub upload throughput
# through the local proxy is low, so each file is retried until it succeeds.
set -u
DIR=/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out
REPO=Gentoo-deepinDE/ubuntu-dde
TAG=repo
TOKEN=$(gh auth token)
U=$(gh api "repos/$REPO/releases/tags/$TAG" -q .upload_url | sed 's/{.*//')
WORKERS=${WORKERS:-3}

upload_one() {
	local f=$1 i rc
	for i in $(seq 1 40); do
		curl -4 -sS --connect-timeout 30 --max-time 1200 \
			-X POST \
			-H "Authorization: Bearer $TOKEN" \
			-H "Content-Type: application/octet-stream" \
			--data-binary @"$f" "$U?name=$(basename "$f")" -o /dev/null \
			-w '%{http_code} %{size_upload} %{speed_upload}\n' \
			>> "/tmp/upload-$i.log" 2>&1
		rc=$?
		code=$(tail -1 "/tmp/upload-$i.log" | awk '{print $1}')
		if [ "$rc" = 0 ] && [ "$code" = 201 ]; then
			echo "OK $(basename "$f")" >> /tmp/uploaded-ok.txt
			return 0
		fi
		sleep $(( i < 10 ? i * 5 : 60 ))
	done
	echo "FAIL $(basename "$f")" >> /tmp/uploaded-ok.txt
	return 1
}
export -f upload_one
export TOKEN U DIR

cd "$DIR" || exit 1
: > /tmp/uploaded-ok.txt
# Refresh the list of assets that already exist.
gh api "repos/$REPO/releases/tags/$TAG" -q '.assets[].name' > /tmp/have-assets.txt 2>/dev/null
python3 - <<'PY' > /tmp/to-upload.txt
import os
have=set(open('/tmp/have-assets.txt').read().split())
base='/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out'
files=sorted((os.path.getsize(os.path.join(base,f)),f) for f in os.listdir(base)
             if f.endswith('.deb') and f not in have)
for _,f in files: print(f)
PY
echo "to upload: $(wc -l < /tmp/to-upload.txt) files"
xargs -P "$WORKERS" -I{} bash -c 'upload_one "$DIR/{}"' < /tmp/to-upload.txt

# Index first, signed metadata last.
for f in Packages Packages.gz; do
	gh release upload "$TAG" --repo "$REPO" --clobber "$f" || echo "retry $f later"
done
for f in ubuntu-deepinde.asc ubuntu-deepinde.gpg Release Release.gpg InRelease; do
	gh release upload "$TAG" --repo "$REPO" --clobber "$f" || echo "retry $f later"
done
echo UPLOAD_ALL_DONE
