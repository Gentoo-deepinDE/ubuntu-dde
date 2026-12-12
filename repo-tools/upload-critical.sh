#!/bin/bash
# Upload the remaining release assets, dependency-critical ones first, then
# rebuild a consistent signed index from whatever is actually on the release.
set -u
DIR=/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out
REPO=Gentoo-deepinDE/ubuntu-dde
TAG=repo
LOG=/tmp/critical-upload.log
: > "$LOG"
TOKEN=$(gh auth token)
U=$(gh api "repos/$REPO/releases/tags/$TAG" -q .upload_url | sed 's/{.*//')

ORDER="dde-daemon_6.3.0-0ubuntu3_amd64.deb
dde-control-center_6.3.0-0ubuntu2_amd64.deb
libncnn_20250503-0ubuntu2_amd64.deb
libncnn-dev_20250503-0ubuntu2_amd64.deb
libdeepin-ocr-plugin-manager_1.0.1-0ubuntu1_amd64.deb
libdeepin-ocr-plugin-manager-dev_1.0.1-0ubuntu1_amd64.deb
deepin-image-viewer_6.1.6-0ubuntu1_amd64.deb
deepin-screen-recorder_6.7.4-0ubuntu1_amd64.deb
deepin-theme-bloom_1.1.32-0ubuntu1_all.deb
deepin-icon-theme_2026.02.28-0ubuntu1_all.deb
deepin-wallpapers_1.7.28-0ubuntu1_all.deb
deepin-livewallpaper-default_1.7.28-0ubuntu1_all.deb
deepin-reader_6.6.6-0ubuntu2_amd64.deb
deepin-music_7.0.74-0ubuntu1_amd64.deb
deepin-font-manager_6.5.45-0ubuntu1_amd64.deb
deepin-album_6.0.71-0ubuntu1_amd64.deb
deepin-draw_6.5.44-0ubuntu1_amd64.deb
deepin-terminal_6.5.43-0ubuntu1_amd64.deb
deepin-diskmanager_6.0.30-0ubuntu1_amd64.deb
deepin-theme-vintage_1.1.32-0ubuntu1_all.deb
deepin-theme-macaron_1.1.32-0ubuntu1_all.deb
deepin-theme-square_1.1.32-0ubuntu1_all.deb
deepin-theme-hazy-color_1.1.32-0ubuntu1_all.deb
deepin-theme-organic-glass_1.1.32-0ubuntu1_all.deb
deepin-livewallpaper-summer-night-breeze_1.7.28-0ubuntu1_all.deb
deepin-livewallpaper-campfire-camping-in-the-forest_1.7.28-0ubuntu1_all.deb
deepin-livewallpaper-sailfish-in-the-deep-sea_1.7.28-0ubuntu1_all.deb
deepin-livewallpaper-cosmic-galaxy-nebula_1.7.28-0ubuntu1_all.deb
dde-api_6.3.0-0ubuntu3_amd64.deb"

upload() {
	local f=$1 i code
	for i in $(seq 1 30); do
		curl -4 -sS --connect-timeout 30 --max-time 1500 \
			-X POST -H "Authorization: Bearer $TOKEN" \
			-H "Content-Type: application/octet-stream" \
			--data-binary @"$DIR/$f" "$U?name=$f" -o /dev/null \
			-w '%{http_code} %{size_upload} %{speed_upload}\n' \
			>> "/tmp/crit-$f.log" 2>&1
		code=$(tail -1 "/tmp/crit-$f.log" | awk '{print $1}')
		[ "$code" = 201 ] && { echo "OK $f $(tail -1 /tmp/crit-$f.log)" >> "$LOG"; return 0; }
		sleep $(( i < 8 ? i * 10 : 90 ))
	done
	echo "FAIL $f" >> "$LOG"
	return 1
}

for f in $ORDER; do
	[ -f "$DIR/$f" ] || { echo "MISSING_LOCAL $f" >> "$LOG"; continue; }
	if grep -qxF "$f" /tmp/have-assets.txt 2>/dev/null; then
		echo "SKIP $f" >> "$LOG"; continue
	fi
	echo "START $f $(date +%H:%M:%S)" >> "$LOG"
	upload "$f" && echo "$f" >> /tmp/have-assets.txt
done

# Rebuild a signed index from the assets that really exist.
echo "FINALIZE $(date +%H:%M:%S)" >> "$LOG"
python3 - <<'PY' >> "$LOG" 2>&1
import os,shutil
base='/mnt/ubuntu/home/halcyon_rain/ppa-work/publish-out'
have=set(open('/tmp/have-assets.txt').read().split())
out='/mnt/ubuntu/home/halcyon_rain/ppa-work/repo-consistent'
shutil.rmtree(out,ignore_errors=True); os.makedirs(out)
for f in os.listdir(base):
    if f.endswith('.deb') and f in have:
        shutil.copy2(os.path.join(base,f),os.path.join(out,f))
print('index input',len(os.listdir(out)))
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
	for i in 1 2 3 4 5 6 7 8; do
		gh release upload "$TAG" --repo "$REPO" --clobber "$meta" >/dev/null 2>&1 && { echo "META_OK $meta" >> "$LOG"; break; }
		sleep 10
	done
done
echo "CRITICAL_DONE $(date +%H:%M:%S)" >> "$LOG"
