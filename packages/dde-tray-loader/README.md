# dde-tray-loader

Ubuntu packaging for the DDE tray plugins and loader, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-tray-loader
- Version: 6.3.0
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The package applies the overlay DBusMenu and tray submenu fixes on top of
the 6.3.0 snapshot.  The `dde-tray-loader-dev` package provides the
`DdeTrayLoader` CMake package required by `dde-shell`.
