# dde-launchpad

Ubuntu packaging for the DDE launcher, used by the `ubuntu-deepinde` APT repository
on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-launchpad
- Version: 6.3.1 (snapshot `6.3.1-r1`)
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Built against the Qt 6 / DTK 6 packages in this repository and against
`libdde-shell-dev`.  The 6.2.x Qt 6 patches are already upstream in 6.3.0,
so no patch series is applied here. The snapshot adds the launcher account avatar/username and fullscreen scroll/sort modes (continuous vertical scrolling with first-letter groups, horizontal category pages) plus the Launcher settings page.
