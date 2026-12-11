# dde-session-shell

Ubuntu packaging for the DDE lock screen and LightDM greeter, used by the
`ubuntu-deepinde` PPA on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-session-shell-snipe
- Snapshot: d287fec (seven commits after 6.2.2)
- Source snapshot: https://github.com/Gentoo-deepinDE/dde-session-shell (tag 6.2.2)
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

Ubuntu 26.04 does not ship the LightDM Qt 6 client library, so this PPA
provides `liblightdm-qt6-3` separately.  The source snapshot already
contains the overlay's Qt 6 visibility and greeter PAM fallback fixes.
