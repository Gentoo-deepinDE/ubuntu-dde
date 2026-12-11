# ubuntu-dde

Debian/Ubuntu packaging for the **Deepin Desktop Environment (DDE) 6.3.x**
stack on Ubuntu 26.04 LTS (`resolute`).

Packages are distributed from a signed APT repository hosted on this
repository's GitHub Release assets. The old Launchpad PPA is no longer used;
Launchpad's build queue was too slow for this dependency chain. The source
packages are still ordinary Debian source packages under `packages/`.

This repository does not contain the desktop source code. It contains the
`debian/` packaging, Ubuntu-specific adjustments and the scripts needed to
build and publish binary packages. When a package needs vendored Go modules
or a source tree with patches already merged, the build-ready snapshot lives
in a standalone per-package repository under
https://github.com/Gentoo-deepinDE (for example `dde-api`).

## Install

```sh
sudo install -d -m 0755 /usr/share/keyrings
curl -fsSL https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/download/repo/ubuntu-deepinde.gpg \
  | sudo tee /usr/share/keyrings/ubuntu-deepinde.gpg >/dev/null

sudo tee /etc/apt/sources.list.d/ubuntu-deepinde.sources >/dev/null <<'EOF'
Types: deb
URIs: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/download/repo
Suites: ./
Components:
Signed-By: /usr/share/keyrings/ubuntu-deepinde.gpg
EOF

sudo apt update
sudo apt install deepin-desktop-full
```

The repository is flat (`Suites: ./`) and is signed by the dedicated key
`11E38F41438658CA4937BA2D9E946C31AAF00906`. The public key is committed as
`repo-tools/ubuntu-deepinde.gpg`; the private key is not in this repository.

Every publish replaces the assets in the rolling `repo` release. Do not
delete that release; the URL above is the stable APT source.

## Upstreams

This repository has two upstreams:

1. **DDE source and patches** — maintained in
   [`Gentoo-deepinDE/dde-overlay`](https://github.com/Gentoo-deepinDE/dde-overlay).
   Package versions, upstream snapshots, downstream patches and build
   decisions land there first. The overlay imports from Fedora DDE Remix and
   Deepin official.
2. **Ubuntu platform** — Qt 6, DTK dependencies and system libraries come
   from the Ubuntu 26.04 archive. Qt is never built, bundled, vendored or
   replaced here.

```text
Deepin official upstream
  https://github.com/linuxdeepin
        │
        ▼  adopted and ported by
Fedora DDE Remix
  https://github.com/Fedora-Remix-DDE
        │
        ├── Gentoo: dde-overlay
        │     versions, patches, build decisions
        │     https://github.com/Gentoo-deepinDE/dde-overlay
        │
        └── Ubuntu: ubuntu-dde (this repository)
              Debian packaging + Ubuntu archive Qt 6
              https://github.com/Gentoo-deepinDE/ubuntu-dde
```

Both distribution trees are maintained together. DDE functional changes and
patches go to `dde-overlay` first; this repository adapts them to Debian
packaging. Ubuntu-only packaging fixes stay here. The Ubuntu archive supplies
Qt 6 and the base system, so the Qt 6 minor version follows the Ubuntu
release.

## Layout

```text
packages/
  <source-package>/
    debian/
repo-tools/
  make-index.py       # build Packages/Release and sign InRelease
  publish.sh          # upload a directory of .deb files to GitHub Release
  ubuntu-deepinde.gpg # public signing key
```

Each directory under `packages/` is one Debian source package. Its `debian/`
directory follows standard Debian packaging and can be built with
`dpkg-buildpackage` or `debuild`.

## Building and publishing

Build binary packages on Ubuntu 26.04:

```bash
sudo apt build-dep .
cd packages/<source-package>
dpkg-buildpackage -b -us -uc
```

Collect all resulting `.deb` files in one directory and publish them:

```bash
GPG_KEY=11E38F41438658CA4937BA2D9E946C31AAF00906 \
  repo-tools/publish.sh /path/to/debs
```

`publish.sh` runs `make-index.py`, which writes `Packages`, `Packages.gz`,
`Release`, `InRelease`, `Release.gpg` and the exported public key, then
uploads them to the `repo` release with `gh release upload --clobber`.

Build order follows the DDE dependency chain: DTK, dde-shell, control center,
launcher, file manager, window manager and treeland, then the desktop
metapackage. A package should only be added to the repository once every
runtime and build dependency is available in Ubuntu 26.04 or is already in
the same repository.

## Status

Ubuntu 26.04 LTS is the initial target; later releases will be enabled when
their Qt 6 and desktop dependencies are compatible. Qt 6 is taken from the
Ubuntu archive, so the Qt 6 minor version follows the Ubuntu release.

- X11 via LightDM: default, supported session.
- Wayland/treeland: experimental, built from the same packaging chain.
- APT source: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo
- Gentoo overlay: https://github.com/Gentoo-deepinDE/dde-overlay
- Historical PPA (no longer updated):
  https://launchpad.net/~up-inhalchu/+archive/ubuntu/ubuntu-deepinde

## Acknowledgements

- **Deepin / UnionTech** for DDE, DTK and the application sources:
  https://github.com/linuxdeepin
- **Fedora DDE Remix** for the Fedora port, treeland/ddm/dde-seatd/portal
  fixes and packaging references: https://github.com/Fedora-Remix-DDE
- **Gentoo DDE contributors** for the overlay, patched sources and build
  decisions: https://github.com/Gentoo-deepinDE/dde-overlay
- The Debian and Ubuntu maintainers of Qt 6, DTK dependencies and the
  archive packages this repository builds against.

## Contributing

Test on Ubuntu 26.04. Report packaging bugs with the Ubuntu version, the
affected source package and the steps to reproduce. Functional changes and
source patches should be proposed in `dde-overlay` first.

## License

GPL-3.0-or-later. Vendored upstream components keep their own licenses.
