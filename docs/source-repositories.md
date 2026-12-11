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
| dde-api | https://github.com/Gentoo-deepinDE/dde-api | `6.3.0` | Go vendor + install-dev patch |
| dde-daemon | https://github.com/Gentoo-deepinDE/dde-daemon | `6.3.0` | Go vendor incl. dde-api 6.3.0 + wallpaper/config patches |
| deepin-pw-check | https://github.com/Gentoo-deepinDE/deepin-pw-check | `6.0.13` | Go vendor + cracklib API detection |
| dde-appearance | https://github.com/Gentoo-deepinDE/dde-appearance | `6.3.0` | GTK/Wayland and DTK theme patches merged |
| dde-shell | https://github.com/Gentoo-deepinDE/dde-shell | `6.3.0` | three-island dock, notification, tray and Qt 6.10 fixes merged |
| dde-control-center | https://github.com/Gentoo-deepinDE/dde-control-center | `6.3.0` | Wobbly, fourth dock mode, Treeland and Qt 6.10 fixes merged |

Packages without a downstream patch series (dtkcommon, dtklog, dtkcore,
dtkgui, dtkdeclarative, dtkwidget, treeland-protocols, wlr-protocols,
dde-launchpad) use the upstream release tarball directly and do not need a
source mirror.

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
