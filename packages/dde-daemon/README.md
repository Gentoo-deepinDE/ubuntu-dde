# dde-daemon

Ubuntu packaging for the DDE session and system daemons, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-daemon
- Version: 6.3.0
- Source snapshot: https://github.com/Gentoo-deepinDE/dde-daemon (tag 6.3.0)
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The Go module tree is vendored, including dde-api 6.3.0, and the two
overlay patches are already merged into the snapshot.  Launchpad builds
with `GO111MODULE=on GOFLAGS=-mod=vendor GOPROXY=off`, so no Go modules or
dde-api-dev package are fetched at build time.

Qt is not bundled: all Qt 6 libraries come from the Ubuntu archive.
