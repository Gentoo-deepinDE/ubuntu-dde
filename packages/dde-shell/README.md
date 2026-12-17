# dde-shell

Ubuntu packaging for the DDE shell, used by the `ubuntu-deepinde` APT repository on
Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-shell
- Version: 6.3.0
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The runtime packages keep the dock, notification, OSD and shell applets.
The source snapshot already contains the overlay patch series:

- three-island fashion dock;
- notification card/bubble layout;
- tray popup lifecycle, submenu retraction/geometry, dock keep-showing
  behaviour and post-6.3.0 display-mode OSD/EGL/XIO fixes;
- solid dock background;
- Qt 6.10 build fixes (`QuickPrivate`, `DS_LIB`, blur branch).

Patches remain in `dde-overlay` and are rebased there; this package pulls
the tagged merged snapshot and does not apply patches at build time.
