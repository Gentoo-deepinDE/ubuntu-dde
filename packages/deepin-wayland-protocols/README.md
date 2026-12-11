# deepin-wayland-protocols

Ubuntu packaging for the Deepin Wayland protocol XML files, used by the
`ubuntu-dde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/deepin-wayland-protocols
- Version: 1.10.0.33
- PPA: `https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo`

This package is data-only: it installs the protocol XML files and the
CMake package files.  `Build-Depends` therefore only needs `cmake`,
`debhelper-compat` and `extra-cmake-modules`; Launchpad builds the binary
package automatically.

## Building the source package

```bash
ver=1.10.0.33
curl -L -o "deepin-wayland-protocols_${ver}.orig.tar.gz" \
  "https://github.com/linuxdeepin/deepin-wayland-protocols/archive/${ver}/deepin-wayland-protocols-${ver}.tar.gz"
tar -xf "deepin-wayland-protocols_${ver}.orig.tar.gz"
rm -rf "deepin-wayland-protocols-${ver}/debian"
cp -a debian "deepin-wayland-protocols-${ver}/"
cd "deepin-wayland-protocols-${ver}"
debuild -S -sa -us -uc -d
debsign ../deepin-wayland-protocols_${ver}-0ubuntu1_source.changes
dput https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo ../deepin-wayland-protocols_${ver}-0ubuntu1_source.changes
```

The upstream tarball is not committed to this repository; the `debian/`
directory is the packaging source of truth.
