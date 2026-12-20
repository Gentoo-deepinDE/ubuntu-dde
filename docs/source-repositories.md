# Source repositories and snapshots

Patches are authored and reviewed in `dde-overlay`. When a package needs a
merged patch series (or a Go `vendor/` tree), a standalone repository under
https://github.com/Gentoo-deepinDE holds the build-ready tree. The overlay
ebuild and the Ubuntu package pull the tagged tree directly; they do not
apply the patch series at build time.

The standalone repositories are **distribution-neutral source trees**. They
must not contain Ubuntu `debian/` packaging; that stays in `ubuntu-dde` under
`packages/<package>/debian/`. Gentoo ebuilds live in `dde-overlay`. A tree can
therefore be consumed by both distributions without either one taking it
over.

## Repositories

| Package | Repository | Tag | Contents |
|---|---|---|---|
| dde-api | https://github.com/Gentoo-deepinDE/dde-api | `6.3.1` | Go vendor + install-dev patch |
| dde-daemon | https://github.com/Gentoo-deepinDE/dde-daemon | `6.3.1` | Go vendor incl. dde-api/wayland + wallpaper/config/timezone patches |
| deepin-pw-check | https://github.com/Gentoo-deepinDE/deepin-pw-check | `6.0.13` | Go vendor + cracklib API detection |
| dde-appearance | https://github.com/Gentoo-deepinDE/dde-appearance | `6.3.1` | GTK/Wayland and DTK theme patches merged |
| dde-shell | https://github.com/Gentoo-deepinDE/dde-shell | `6.3.1` | Fedora fix/crash base with three-island dock, notification, layer-shell and tray patches merged |
| dde-control-center | https://github.com/Gentoo-deepinDE/dde-control-center | `6.3.1-r3` | Wobbly, dock mode, Treeland font-state, window-effect and avoidance switches, regional-format sync and Launcher settings page merged |
| dtkcore | https://github.com/Gentoo-deepinDE/dtkcore | `6.7.56` | DTK core, neutral snapshot |
| dtkgui | https://github.com/Gentoo-deepinDE/dtkgui | `6.7.56` | DTK GUI, neutral snapshot |
| dtkwidget | https://github.com/Gentoo-deepinDE/dtkwidget | `6.7.56` | DTK widget, neutral snapshot |
| dde-session-shell | https://github.com/Gentoo-deepinDE/dde-session-shell | `6.3.1` | security-question reset/auth switching, LightDM Qt 6 and greeter PAM fallback fixes merged |
| dde-session-ui | https://github.com/Gentoo-deepinDE/dde-session-ui | `6.1.0-r2` | tests disabled and Qt6 GuiPrivate lookup fixed |
| dde-services | https://github.com/Gentoo-deepinDE/dde-services | `6.3.1` | Fedora Remix snapshot with GlobalShortcuts duplicate-trigger fix |
| treeland | https://github.com/Gentoo-deepinDE/treeland | `0.12.5-r2` | release asset: Fedora enhanced release 50 (`5650caf`) with the overlay window-effect, portal, close-shatter and avoidance patches merged |
| dde-wlroots | https://github.com/Gentoo-deepinDE/dde-wlroots | `0.20.2-ca4ef69` | release asset: enhanced `ca4ef69` (0.20.2-11) with the overlay Wayland/pixman floors and functional fixes merged |
| deepin-wallpapers-classic | https://github.com/Gentoo-deepinDE/deepin-wallpapers-classic | `1.0` | historical Deepin 15/20/23 and UOS Home wallpapers |
| deepin-service-manager | https://github.com/Gentoo-deepinDE/deepin-service-manager | `6.3.1` | neutral snapshot |
| dde-application-manager | https://github.com/Gentoo-deepinDE/dde-application-manager | `6.3.1` | neutral snapshot |
| dde-session | https://github.com/Gentoo-deepinDE/dde-session | `6.3.1` | neutral snapshot |
| dde-network-core | https://github.com/Gentoo-deepinDE/dde-network-core | `6.3.1` | neutral snapshot with the stock-NM compat layer and dock Wayland private-module fix |
| dde-tray-loader | https://github.com/Gentoo-deepinDE/dde-tray-loader | `6.3.1` | clock, start-limit, system-monitor, translucency and DBusMenu/submenu patches merged |
| dde-file-manager | https://github.com/Gentoo-deepinDE/dde-file-manager | `6.6.16` | event-converter, valid-screen retry, property-dialog and Wayland completer fixes merged |
| dde-launchpad | https://github.com/Gentoo-deepinDE/dde-launchpad | `6.3.1-r1` | account avatar/username, fullscreen continuous vertical scroll, first-letter groups and horizontal category pages |
| deepin-voice-note | https://github.com/Gentoo-deepinDE/deepin-voice-note | `6.6.10` | release asset: upstream 6.6.10 with Qt 6 / DTK 6 port fixes and libdmr backend |

Packages without a downstream patch series may use the upstream release
tarball directly; the table lists the shared mirrors kept for the two-target
build.  The DTK mirrors were added for the 2026-12-13 Fedora sync so both
targets consume the same source.

## Updating a snapshot

1. Rebase the patch series in `dde-overlay` on the new upstream release.
2. Regenerate the standalone tree with the patches applied.
3. Commit and tag the standalone repository.
4. Bump the ebuild (`-rN` if the version is unchanged) and point
   `SRC_URI` at the new tag.
5. Regenerate the Ubuntu `.orig.tar.gz` from the same tag and rebuild the
   source package.

## Large trees

`dde-control-center` is about 57 MB.  Its repository history is split into
small commits so it can be pushed through a slow link; the tag still points
at the complete merged tree.
