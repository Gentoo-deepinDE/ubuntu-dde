# ubuntu-dde

Debian/Ubuntu packaging for the **Deepin Desktop Environment (DDE) 6.2.x**
stack, used by the [`ubuntu-dde` PPA](https://launchpad.net/~up-inhalchu/+archive/ubuntu/ubuntu-dde).

This repository is not a fork of DDE and does not contain the desktop source
code. It contains the `debian/` packaging, Ubuntu-specific adjustments and the
scripts needed to build source packages for the PPA.

## Relationship to `dde-overlay`

**All packaged software updates in this repository are based entirely on
[`Gentoo-deepinDE/dde-overlay`](https://github.com/Gentoo-deepinDE/dde-overlay).**

The Gentoo overlay is the source of truth for:

- package versions and upstream snapshots;
- downstream patches and fixes (including the three-island dock and Wobbly
  windows);
- dependency and build configuration decisions.

Changes should be made in `dde-overlay` first. This repository then adapts them
to Debian/Ubuntu packaging. Ubuntu-only packaging fixes (for example, a
`debian/control` dependency rename) are welcome here, but functional source
changes belong in the overlay first. If a patch is needed on Ubuntu, it must
also be tracked in the overlay or explicitly documented as Ubuntu-only.

## Layout

```text
packages/
  <source-package>/
    debian/
scripts/
  build-ppa.sh
```

Each directory under `packages/` is one Debian source package. Its `debian/`
directory follows standard Debian packaging and can be built with
`debuild`/`gbp`.

## Building and uploading

On Ubuntu 26.04 LTS:

```bash
sudo apt install devscripts debhelper dput
cd packages/<source-package>
sudo apt build-dep .
debuild -S -sa
debsign ../<package>_<version>_source.changes
dput ppa:up-inhalchu/ubuntu-dde ../<package>_<version>_source.changes
```

Build order follows the DDE dependency chain: DTK, dde-shell, control center,
launcher, file manager, window manager, then the desktop metapackage.

## Status

Early development. Ubuntu 26.04 LTS is the initial target; later releases will
be enabled when their Qt 6 and desktop dependencies are compatible. Qt 6 is
taken from the Ubuntu archive, so the Qt 6 minor version follows the Ubuntu
release.

- X11 via LightDM: default, supported session.
- Wayland/treeland: experimental.
- Launchpad project: https://launchpad.net/ubuntu-dde
- PPA: https://launchpad.net/~up-inhalchu/+archive/ubuntu/ubuntu-dde
- Gentoo overlay: https://github.com/Gentoo-deepinDE/dde-overlay

## Contributing

Test on Ubuntu 26.04. Report packaging bugs with the Ubuntu version, the
affected source package and the steps to reproduce. Functional changes and
source patches should be proposed in `dde-overlay` first.

## License

GPL-3.0-or-later. Vendored upstream components keep their own licenses.

## 中文说明

本仓库是 DDE 6.2.x 的 Debian/Ubuntu 打包仓库，供 `ubuntu-dde` PPA 使用。

**本仓库的所有软件更新完全基于
[`Gentoo-deepinDE/dde-overlay`](https://github.com/Gentoo-deepinDE/dde-overlay)。**
版本、上游快照、下游补丁和构建决策都以 overlay 为准；请先在 overlay 中修改，
再同步到这里。这里只保留 Debian/Ubuntu 打包层和 Ubuntu 专用适配。
