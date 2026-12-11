# treeland-protocols

Ubuntu packaging for the Treeland Wayland protocol XML files, used by the
`ubuntu-dde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/treeland-protocols
- Version: 0.9.1
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

This package is data-only.  It installs the protocol XML files under
`/usr/share/treeland-protocols` and the `TreelandProtocols` CMake package
and pkg-config metadata used by dtkgui, treeland and dde-shell.

It must be published before `dtkgui`, because `dtkgui` enables its
Treeland window-decoration/appearance support when the CMake package is
available.
