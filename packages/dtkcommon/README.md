# dtkcommon

Ubuntu packaging for the DTK common build helper data, used by the
`ubuntu-dde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkcommon
- Version: 6.7.56
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

This package is data-only: it installs the DTK preference JSON and the
CMake package files (`Dtk`, `Dtk6`, `DtkBuildHelper`) used by the rest of
the DTK stack.

## Building the source package

```bash
ver=6.7.56
curl -L -o "dtkcommon_${ver}.orig.tar.gz" \
  "https://github.com/linuxdeepin/dtkcommon/archive/${ver}/dtkcommon-${ver}.tar.gz"
tar -xf "dtkcommon_${ver}.orig.tar.gz"
rm -rf "dtkcommon-${ver}/debian"
cp -a debian "dtkcommon-${ver}/"
cd "dtkcommon-${ver}"
debuild -S -sa -us -uc -d
debsign ../dtkcommon_${ver}-0ubuntu1_source.changes
dput https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo ../dtkcommon_${ver}-0ubuntu1_source.changes
```

The upstream tarball is not committed to this repository; the `debian/`
directory is the packaging source of truth.
