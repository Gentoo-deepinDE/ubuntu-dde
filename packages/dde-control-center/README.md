# dde-control-center

Ubuntu packaging for the DDE control center, used by the
`ubuntu-deepinde` GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-control-center
- Version: 6.3.1 (snapshot `6.3.1-r3`)
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The source snapshot already contains the overlay patch series:

- Wobbly windows switch (X11 KWin effect);
- fourth dock mode matching dde-shell's three-island layout;
- system information, eye-comfort and Treeland/Wayland fixes;
- Qt 6.10 build fixes.

Patches remain in `dde-overlay` and are rebased there; this package pulls
the tagged merged snapshot and does not apply patches at build time.

Snapshot `6.3.1-r3` adds the dedicated Launcher settings category
(fullscreen scroll direction and sorting, windowed sorting).

`-DDISABLE_AUTHENTICATION=ON` skips the face/fingerprint plugin (which
needs `libdareader`) for now; the rest of the control center is complete.
