# dtkcore

Ubuntu packaging for the DTK core library, used by the the `ubuntu-dde` APT repository on
Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkcore
- Version: 6.7.55
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  Tests, examples and API
documentation are disabled so the package does not need GTest, Qt Test or
Doxygen at build time.  The systemd journal appender is enabled
(`-DBUILD_WITH_SYSTEMD=ON`).

## Build dependencies

The package builds against the other DTK packages from this repository:

- `libdtkcommon-dev` (dtkcommon)
- `libdtk6log-dev` (dtklog)

Qt 6.10 comes from the Ubuntu 26.04 archive; `qt6-base-private-dev` is
required because dtkcore uses Qt private headers on Qt >= 6.10.

## Building the source package

```bash
ver=6.7.55
curl -L -o "dtkcore_${ver}.orig.tar.gz" \
  "https://github.com/linuxdeepin/dtkcore/archive/${ver}/dtkcore-${ver}.tar.gz"
tar -xf "dtkcore_${ver}.orig.tar.gz"
rm -rf "dtkcore-${ver}/debian"
cp -a debian "dtkcore-${ver}/"
cd "dtkcore-${ver}"
debuild -S -sa -us -uc -d
debsign ../dtkcore_${ver}-0ubuntu1_source.changes
dput https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo ../dtkcore_${ver}-0ubuntu1_source.changes
```

The upstream tarball is not committed to this repository; the `debian/`
directory is the packaging source of truth.
