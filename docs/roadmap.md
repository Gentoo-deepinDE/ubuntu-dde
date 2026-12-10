# PPA roadmap

Target: Ubuntu 26.04 (resolute), `ppa:up-inhalchu/ubuntu-deepinde`.

The build order follows the dependency chain.  A package can only be built
after the packages listed before it have published successfully.

## DTK base

1. `dtkcommon` (data / CMake helpers) - uploaded
2. `dtklog` (Qt 6 logging library) - packaged, awaiting upload
3. `dtkcore` (Qt 6 core library) - packaged
4. `dtkgui` (Qt 6 GUI library)
5. `dtkdeclarative` (Qt Quick / QML library)
6. `dtkwidget` (Qt Widgets library)

Only the Qt 6 build is packaged (`-DDTK5=OFF`).  Qt comes from the Ubuntu
archive; do not add a Qt minor version to package or PPA text.

## DDE base

7. `dde-qt-dbus-factory`
8. `dde-api`, `dde-daemon`
9. `dde-appearance`, `dde-launchpad`, `dde-control-center`
10. `dde-shell` (three-island dock patches)
11. `dde-file-manager` and its DTK/Qt 6 dependencies
12. remaining DDE session, portal, theme and tray packages

## Treeland (experimental)

13. `dde-wlroots`, `treeland-protocols`, `treeland`, `ddm`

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
