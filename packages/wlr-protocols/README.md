# wlr-protocols

Ubuntu packaging for the wlroots Wayland protocol XML files, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/swaywm/wlr-protocols
- Snapshot: b010a03648b88d143236de193bddbfea0c08bc84
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

Data-only package: XML protocols plus pkg-config metadata.  Since
0.0.1-0ubuntu2 the package applies the wlroots v4
wlr-output-management-unstable-v1.xml additions (release requests and
adaptive_sync events) required by dde-shell's Wayland display-mode OSD.
