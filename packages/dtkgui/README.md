# dtkgui

Ubuntu packaging for the DTK GUI library, used by the the `ubuntu-dde` APT repository on
Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkgui
- Version: 6.7.55
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  Treeland protocol support
is enabled (`-DDTK_DISABLE_TREELAND=OFF`) and depends on `treeland-protocols`
from this repository, so X11, regular Wayland and the Treeland session all get the
same window-decoration and appearance code paths.

Runtime packages include the shared library, its image-format plugins and
the DTK GUI utilities, not just the development files.
