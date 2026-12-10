# PPA roadmap

Target: Ubuntu 26.04 (resolute), `ppa:up-inhalchu/ubuntu-deepinde`.

Build order follows the dependency chain.  A package is only uploaded when
every Build-Depends is available in the Ubuntu 26.04 archive or has been
published earlier in this PPA, and its version constraint is satisfied.

## Qt policy

Qt 6 comes from the Ubuntu 26.04 archive (currently 6.10).  This PPA does
not build, bundle, vendor or replace Qt itself.  Do not add a Qt minor
version to package or PPA text.

Ubuntu archive packages may be replaced only when the replacement keeps the
DDE session buildable and the impact is limited to users who explicitly add
this PPA.  Qt packages and the Qt 5 `libdframeworkdbus2` are not replaced;
DDE 6.3 does not use them.

## DTK base

1. `dtkcommon` (data / CMake helpers) - uploaded
2. `dtklog` (Qt 6 logging library) - uploaded
3. `dtkcore` (Qt 6 core library) - uploaded
4. `treeland-protocols` (Wayland protocols) - uploaded
5. `dtkgui` (Qt 6 GUI library, Treeland support enabled) - uploaded
6. `dtkdeclarative` (Qt Quick / QML library) - uploaded
7. `dtkwidget` (Qt Widgets library) - uploaded

Only the Qt 6 build is packaged (`-DDTK5=OFF`).

## DDE base

8. `dde-api` (Go, vendored snapshot) - uploaded
9. `dde-daemon` (Go, vendored snapshot with dde-api 6.3.0) - uploaded
10. `dde-application-manager` - uploaded
11. `dde-tray-loader` - uploaded
12. `deepin-pw-check` - uploaded
13. `wlr-protocols` - uploaded
14. `dde-launchpad` - uploaded
15. `dde-control-center` - uploaded
16. `dde-appearance` - uploaded (merged snapshot revision pending)
17. `dde-shell` (three-island dock patches) - uploaded (merged snapshot revision pending)
18. `dde-session-shell` (needed by dde-network-core and the greeter)
19. `dde-network-core` (needs dde-session-shell-dev; includes the NM flags fix)
20. `dde-file-manager` and its DTK/Qt 6 dependencies
21. remaining DDE session, portal, theme and tray packages

## Treeland (experimental)

22. `dde-wlroots`, `treeland`, `ddm`

The Vulkan renderer needs Qt 6.11 APIs and must be disabled for Ubuntu
26.04's Qt 6.10.  The overlay patch
`treeland/files/08-vulkan-renderer-option.patch` adds the
`WAYLIB_VULKAN_RENDERER` CMake option; the Ubuntu package must configure
with `-DWAYLIB_VULKAN_RENDERER=OFF`.

## Metapackage (last)

`deepin-desktop-full` is a source-only metapackage.  Its `Depends` must
mirror the runtime packages of the overlay meta
(`dde-base/deepin-desktop-full`) using the Ubuntu binary package names
produced by this PPA.  Do not upload it until all of its dependencies have
published.

## Source snapshots

`dde-overlay` is also the patch repository: its `files/` directories are
small and are the source of truth.  C++/QML packages use the upstream
tarball plus the overlay patch series; they do not get a full source mirror.

Only packages that need a Go `vendor/` tree (currently `dde-api` and
`dde-daemon`) have a standalone source snapshot repository under
https://github.com/Gentoo-deepinDE.  For those, the Ubuntu packaging
consumes the tagged snapshot as its `.orig.tar.gz`; the patches still
remain in `dde-overlay`.

Gentoo ebuilds follow the same split:

- patches are kept in `dde-overlay` and are only applied while initially
  packaging and testing a version;
- normal ebuild builds pull the tagged, build-ready snapshot from
  `https://github.com/Gentoo-deepinDE/<package>` and do not re-apply the
  patch series.
