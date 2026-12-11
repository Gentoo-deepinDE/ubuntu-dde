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

## Ubuntu release support

Packaging targets one Ubuntu series per repository suite. The source tree is
shared, but each series is built and published separately because Qt 6,
glibc, the Go/Rust toolchains and library sonames differ.

| Ubuntu series | Suite | Release tag | Status |
| --- | --- | --- | --- |
| 26.04 LTS | `resolute` | `repo` | primary, fully tested |
| 26.10 | `26.10` | `repo-26.10` | best effort |
| 27.04 | `27.04` | `repo-27.04` | development |
| 28.04 LTS | `28.04` | `repo-28.04` | next LTS target |

Publish a non-LTS series with its own suite and release tag:

```bash
SUITE=26.10 repo-tools/publish.sh /path/to/debs
```

The `Release` file records the matching `Suite` and the Ubuntu series
`Version` (for example `26.04`), and the packages are
uploaded to a separate GitHub Release, so publishing 26.10 never overwrites
26.04. Users select the suite with `Suites: ./` and the corresponding
`releases/download/repo-<suite>` URL.

Support policy:

- Each suite is supported while its Ubuntu series is supported by Ubuntu
  (until the Ubuntu archive reaches EOL).
- At EOL this repository stops publishing that suite. The release notes are
  marked archived, and the release tag may be deleted after a short grace
  period so existing users can still upgrade or pin.
- Deleting a tag is destructive for anyone still using it. Announce the
  deletion in the repository before removing assets.

- 26.04 LTS is the primary target and is fully tested.
- 26.10 and 27.04 are best-effort; their failures do not block 26.04.
- 28.04 LTS becomes the next primary target; porting starts at alpha.
- Qt 6 always comes from the target series' archive. Do not pin a Qt minor;
  treeland's Vulkan renderer feature-detects Qt >= 6.11.
- DTK is rebuilt for each series.
- Use one `main` branch with suite conditionals until patches diverge, then
  branch per series.

## Upstreams

`ubuntu-dde` has one direct upstream, `dde-overlay`. The overlay receives
changes through two paths: directly from Deepin official, and through the
Fedora DDE Remix port.

```text
Deepin official
  https://github.com/linuxdeepin
        │
        ├──────────────────────────────┐
        │ original source              │ original source
        ▼                              │
Fedora DDE Remix                       │
  https://github.com/Fedora-Remix-DDE  │
        │ Qt 6 port, Fedora fixes      │
        ▼                              ▼
Gentoo-deepinDE/dde-overlay  (direct upstream)
  https://github.com/Gentoo-deepinDE/dde-overlay
        │ versions, snapshots, patches and build decisions
        ▼
Gentoo-deepinDE/ubuntu-dde  (this repository)
        Debian/Ubuntu packaging + Ubuntu archive Qt 6
```

DDE functional changes and patches go to `dde-overlay` first; this repository
adapts them to Debian packaging. Ubuntu-only packaging fixes stay here. The
Ubuntu archive supplies Qt 6 and the base system, so the Qt 6 minor version
follows the Ubuntu release. See [`docs/upstream.md`](docs/upstream.md) for the
full synchronization rules and package mapping.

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
