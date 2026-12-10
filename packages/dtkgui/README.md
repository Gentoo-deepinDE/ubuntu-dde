# dtkgui

Ubuntu packaging for the DTK GUI library, used by the `ubuntu-dde` PPA on
Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dtkgui
- Version: 6.7.55
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  Treeland protocol support
is enabled (`-DDTK_DISABLE_TREELAND=OFF`) and depends on `treeland-protocols`
from this PPA, so X11, regular Wayland and the Treeland session all get the
same window-decoration and appearance code paths.

Runtime packages include the shared library, its image-format plugins and
the DTK GUI utilities, not just the development files.
