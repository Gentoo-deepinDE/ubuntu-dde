# dde-session-shell

Ubuntu packaging for the DDE lock screen and LightDM greeter, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-session-shell-snipe
- Snapshot: d287fec (seven commits after 6.2.2)
- Source snapshot: https://github.com/Gentoo-deepinDE/dde-session-shell (tag 6.2.2)
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Ubuntu 26.04 does not ship the LightDM Qt 6 client library, so this repository
provides `liblightdm-qt6-3` separately.  The source snapshot already
contains the overlay's Qt 6 visibility and greeter PAM fallback fixes.
