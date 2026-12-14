#!/bin/bash
# build-one.sh <source tarball> <source dir> <debian dir> [extra setup command]
set -u
W=/mnt/ubuntu/home/halcyon_rain/ppa-work
tar=$1; dir=$2; deb=$3
rm -rf "$W/$dir"
mkdir -p "$W/$dir"
tar -xzf "$tar" -C "$W/$dir" --strip-components=1 || exit 1
rm -rf "$W/$dir/debian"
cp -a "$deb" "$W/$dir/" || exit 1

if [ "$(basename $tar)" != "$(basename $dir).orig.tar.gz" ]; then
  cp -f "$tar" "$W/$(echo $dir | sed 's/-[0-9].*//')_$(echo $dir | sed 's/^[^-]*-//').orig.tar.gz"
fi
chown -R halcyon_rain:halcyon_rain "$W/$dir"
arch-chroot /mnt/ubuntu su - halcyon_rain -c "cd /home/halcyon_rain/ppa-work/$dir && DEB_BUILD_OPTIONS=parallel=18 dpkg-buildpackage -b -us -uc -d" > "/tmp/ub-$dir.log" 2>&1
rc=$?
echo "$dir rc=$rc"
exit $rc
