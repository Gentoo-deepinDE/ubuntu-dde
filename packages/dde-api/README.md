# dde-api

Ubuntu packaging for DDE API, used by the `ubuntu-deepinde` PPA on Ubuntu
26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-api
- Version: 6.3.0
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

The Go module tree is vendored into the source tarball, so Launchpad
builds with `GO111MODULE=on GOFLAGS=-mod=vendor GOPROXY=off`.  No
golang-*-dev packages are needed.

The Ubuntu package does not touch the Deepin GRUB theme unless
`/boot/grub/themes/deepin` already exists.
