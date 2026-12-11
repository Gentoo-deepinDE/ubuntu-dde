# dtkwidget

Ubuntu packaging for the DTK widget library, used by the the `ubuntu-dde` APT repository
on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkwidget
- Version: 6.7.55
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  Translations are compiled
into the library and also installed under
`/usr/share/dtk6/DWidget/translations`, so runtime translations work
without the development package.
