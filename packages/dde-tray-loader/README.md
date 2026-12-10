# dde-tray-loader

Ubuntu packaging for the DDE tray plugins and loader, used by the
`ubuntu-deepinde` PPA on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-tray-loader
- Version: 6.2.2
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

This version is kept at 6.2.2 because its tray, datetime and system-tray
plugins work with the DDE 6.3 shell.  The `dde-tray-loader-dev` package
provides the `DdeTrayLoader` CMake package required by `dde-shell`.
