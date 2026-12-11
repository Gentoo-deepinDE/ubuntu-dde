# deepin-desktop-schemas

Ubuntu packaging for the DDE GSettings schemas, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/deepin-desktop-schemas
- Version: 6.0.13
- Source snapshot: https://github.com/Gentoo-deepinDE/deepin-desktop-schemas (tag 6.0.13)
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The schema override tool is built offline from the vendored Go tree and
`dh_installgsettings` registers the schemas with GLib.
