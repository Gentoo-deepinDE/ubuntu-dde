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

## Upstream chain

Updates and fixes flow in one direction:

```text
Deepin official upstream
  https://github.com/linuxdeepin
        |
        v  adopted and ported by
Fedora DDE Remix
  https://github.com/Fedora-Remix-DDE
        |
        v  packaged and maintained by
Gentoo-deepinDE/dde-overlay
  https://github.com/Gentoo-deepinDE/dde-overlay
        |
        v  Debian/Ubuntu packaging in
Gentoo-deepinDE/ubuntu-dde (this repository)
        |
        v  locally built and published as
GitHub Release APT repository (`repo` tag)
```

**All packaged software updates in this repository follow
[`Gentoo-deepinDE/dde-overlay`](https://github.com/Gentoo-deepinDE/dde-overlay).**

The Gentoo overlay is the source of truth for:

- package versions and upstream snapshots;
- downstream patches and fixes (including the three-island dock and Wobbly
  windows);
- dependency and build configuration decisions.

Changes must be made in `dde-overlay` first. This repository then adapts them
to Debian/Ubuntu packaging. Ubuntu-only packaging fixes (for example, a
`debian/control` dependency rename) are welcome here, but functional source
changes belong in the overlay first. If a patch is needed on Ubuntu, it is
kept in the overlay as well; the per-package source snapshot is generated
from that patch set.

The overlay in turn follows the Fedora DDE Remix port and the Deepin official
sources. Their fixes are imported through the overlay, not independently in
this repository.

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

## 中文说明

本仓库是 DDE 6.3.x 的 Debian/Ubuntu 打包仓库，目标系统为 Ubuntu 26.04
（resolute）。二进制包通过本仓库 GitHub Release 的签名 APT 源发布；旧的
Launchpad PPA 已停止使用，因为其构建队列对这条依赖链来说太慢。

安装方式见上方英文的 `Install` 一节。APT 源固定指向 `repo` release，签名密钥
指纹为 `11E38F41438658CA4937BA2D9E946C31AAF00906`，公钥在
`repo-tools/ubuntu-deepinde.gpg`，私钥不进入仓库。

需要 vendor Go 模块或已合并补丁的源码快照，放在
`https://github.com/Gentoo-deepinDE/<包名>` 的独立仓库中。

**本仓库的所有软件更新完全跟随
[`Gentoo-deepinDE/dde-overlay`](https://github.com/Gentoo-deepinDE/dde-overlay)。**
版本、上游快照、下游补丁和构建决策都以 overlay 为准；请先在 overlay 中修改，
再同步到这里。这里只保留 Debian/Ubuntu 打包层和 Ubuntu 专用适配。

上游关系：

```text
Deepin 官方  https://github.com/linuxdeepin
      ↓ 由 Fedora DDE Remix 移植
Fedora DDE Remix  https://github.com/Fedora-Remix-DDE
      ↓ 由 dde-overlay 维护
Gentoo-deepinDE/dde-overlay  https://github.com/Gentoo-deepinDE/dde-overlay
      ↓ Debian/Ubuntu 打包
Gentoo-deepinDE/ubuntu-dde（本仓库）
      ↓ 本地构建后发布
GitHub Release APT 源（repo tag）
```

上游修复先进入 overlay，再同步到本仓库；Ubuntu 只做打包适配。补丁原件保存
在 overlay 中，源码快照仓库只保存合并后的可构建源码。

鸣谢：感谢 Deepin / 统信提供 DDE、DTK 与各应用源码，感谢 Fedora DDE Remix
提供移植、treeland/ddm/dde-seatd/portal 修复和打包参考，感谢 Gentoo DDE
贡献者维护 overlay 与补丁。
