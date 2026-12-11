# dtklog

Ubuntu packaging for the DTK logging library, used by the `ubuntu-dde`
GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtklog
- Version: 6.7.56
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  The systemd journal
appender is enabled (`-DBUILD_WITH_SYSTEMD=ON`), so `libsystemd-dev` is a
build dependency.

## Building the source package

```bash
ver=6.7.56
curl -L -o "dtklog_${ver}.orig.tar.gz" \
  "https://github.com/linuxdeepin/dtklog/archive/${ver}/dtklog-${ver}.tar.gz"
tar -xf "dtklog_${ver}.orig.tar.gz"
rm -rf "dtklog-${ver}/debian"
cp -a debian "dtklog-${ver}/"
cd "dtklog-${ver}"
debuild -S -sa -us -uc -d
debsign ../dtklog_${ver}-0ubuntu1_source.changes
dput https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo ../dtklog_${ver}-0ubuntu1_source.changes
```

The upstream tarball is not committed to this repository; the `debian/`
directory is the packaging source of truth.
