# deepin-pw-check

Ubuntu packaging for the DDE password check service, used by the
`ubuntu-deepinde` PPA on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/deepin-pw-check
- Version: 6.0.13
- Source snapshot: https://github.com/Gentoo-deepinDE/deepin-pw-check (tag 6.0.13)
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

The snapshot vendors the Go modules and detects the cracklib `Mangle()`
signature at build time, so the same tree builds against Ubuntu 26.04's
cracklib 2.9 and newer 2.10 releases.
