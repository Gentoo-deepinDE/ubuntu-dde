# dtkdeclarative

Ubuntu packaging for the DTK declarative (Qt Quick/QML) library, used by
the `ubuntu-dde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkdeclarative
- Version: 6.7.56
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  The runtime packages keep
the QML plugin under `/usr/lib/<triplet>/qt6/qml/org/deepin/dtk`, the
Chameleon style module and its translations, so DDE applications can load
the DTK QML types without the development package installed.
