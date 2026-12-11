# Upstreams and synchronization

This document describes where the Ubuntu packages come from, what is
inherited, what is changed for Ubuntu, and how to update a package without
breaking the dependency chain.

## 1. Upstream graph

`ubuntu-dde` has **one direct upstream**, `dde-overlay`. The overlay receives
changes through **two paths**: directly from Deepin official, and through the
Fedora DDE Remix port.

```text
Deepin official
https://github.com/linuxdeepin
        │
        ├──────────────────────────────┐
        │ original source code,        │ original source code,
        │ releases, DTK, dde-shell,    │ releases, DTK, dde-shell,
        │ dde-daemon, treeland, apps   │ dde-daemon, treeland, apps
        ▼                              │
Fedora DDE Remix                       │
https://github.com/Fedora-Remix-DDE    │
        │ Fedora's upstream is         │
        │ Deepin official; provides    │
        │ the Qt 6 port and fixes      │
        ▼                              ▼
Gentoo-deepinDE/dde-overlay  (direct upstream of this repo)
https://github.com/Gentoo-deepinDE/dde-overlay
        │ versions · snapshots · patch queue · package split
        │ · build decisions · Gentoo-specific fixes
        ▼
Gentoo-deepinDE/ubuntu-dde  (this repository)
        Debian/Ubuntu packaging · Ubuntu archive Qt 6 · APT repo
```

- **Direct upstream:** `dde-overlay`. Every DDE version, source snapshot and
  downstream patch is expected to exist there first.
- **Original upstream:** Deepin official (`linuxdeepin`), the source of DDE,
  DTK, dde-shell, dde-daemon, treeland and the applications. It feeds both
  Fedora DDE Remix and the Gentoo overlay directly.
- **Porting upstream:** Fedora DDE Remix. Its own upstream is Deepin official;
  it provides the Qt 6 port and Fedora integration work, which also flows into
  `dde-overlay`.
- **Ubuntu platform:** Qt 6, DTK runtime/build dependencies and base system
  libraries come from the Ubuntu 26.04 archive. The Ubuntu archive is a
  platform dependency, not a DDE source upstream. Qt is never built, bundled,
  vendored or replaced by this repository.

## 2. What each upstream provides

| Upstream | Provides | Does not provide |
| --- | --- | --- |
| Deepin official (`linuxdeepin`) | DDE source repositories, DTK, dde-shell, dde-daemon, dde-session, treeland, applications, translations, upstream release tags | Debian packaging, Fedora/Ubuntu integration |
| Fedora DDE Remix (`Fedora-Remix-DDE`) | Qt 6 port, Fedora packaging, patches for newer compilers/libraries, treeland/ddm/dde-seatd/portal integration, runtime fixes. Its upstream is Deepin official. | Debian packaging, Gentoo ebuilds |
| `dde-overlay` (direct) | Ebuilds, pinned versions, source snapshots, patch queue, package split, DTK/Qt build options, Gentoo-specific fixes (three-island dock, Wobbly windows, notification and fourth dock mode). It imports directly from Deepin official and from Fedora DDE Remix. | Debian `debian/` directories, Ubuntu package names |
| `ubuntu-dde` (this repo) | `debian/` packaging, Ubuntu binary/source package names, multiarch paths, systemd/udev/D-Bus layout, Ubuntu archive Qt 6 integration, vendored Go snapshots, signed GitHub APT repository | DDE functional source changes, new upstream versions |
| Ubuntu 26.04 archive | Qt 6, system libraries, compilers, base packages | DDE source code, DDE patches |

## 3. Synchronization rules

1. **Versions originate in `dde-overlay`.** Do not bump a DDE package here
   before the corresponding ebuild and snapshot exist in the overlay.
2. **Patches originate in `dde-overlay`.** A functional patch must be added
   to the overlay's `files/` directory first. This repository then either
   carries the Debian patch during initial packaging or consumes the merged
   source snapshot.
3. **Ubuntu-only packaging changes stay here.** Examples: `debian/control`
   dependency names, `debian/rules` build options, `debian/install` paths,
   `debian/changelog`, source package names, and Ubuntu-specific build
   profiles.
4. **Cross-distro fixes go to the overlay first.** If Ubuntu needs a source
   change that Gentoo does not yet have, add it to the overlay and then
   import it here. Do not maintain a second patch queue in this repository.
5. **Qt 6 is external.** Build-Depends use Ubuntu's Qt 6 packages. Never add
   a Qt build, a Qt vendored copy, or a Qt version pin to package text.
6. **DTK is Qt 6 only.** The Ubuntu packaging builds DTK 6 (`-DDTK5=OFF`);
   DTK 5 is not packaged.
7. **Build-ready snapshots are separate repositories.** Packages that need
   Go vendoring or a merged patch set get a standalone repository under
   `https://github.com/Gentoo-deepinDE/<package>`. The Ubuntu source package
   consumes the tagged snapshot as its `.orig.tar.gz`.

## 4. Update workflow

For each package, in dependency order:

1. **Check the overlay.** Read the current ebuild, its `SRC_URI`, its
   `PATCHES`, and its `RDEPEND`/`BDEPEND`.
2. **Update the packaged version.** Match the upstream version from the
   overlay. The Debian revision starts at `-0ubuntu1` for a new upstream
   version.
3. **Refresh patches.** Rebase the Debian patch series against the new source
   or switch to the merged snapshot. Drop patches that are already upstream.
4. **Update `debian/control`.** Keep DTK version floors
   (`libdtk6*-dev (>= 6.7.55)`) so Ubuntu's DTK 6.0.50 is never selected.
   Keep dependency names aligned with the Ubuntu archive and with packages
   already published in this repository.
5. **Build binary packages locally** on Ubuntu 26.04:

   ```bash
   sudo apt build-dep .
   dpkg-buildpackage -b -us -uc
   ```

6. **Test install in a clean Ubuntu 26.04 environment.** Check the session,
   the binaries, D-Bus services, systemd units and desktop files.
7. **Publish** the resulting `.deb` files:

   ```bash
   GPG_KEY=11E38F41438658CA4937BA2D9E946C31AAF00906 \
     repo-tools/publish.sh /path/to/debs
   ```

8. **Commit the packaging change** here, and keep the overlay commit
   referenced in the commit message when the change comes from Gentoo.

## 5. Package mapping

The names are not always identical between Gentoo and Ubuntu. The important
mappings are:

| Overlay package | Ubuntu source package | Main Ubuntu binaries |
| --- | --- | --- |
| `dtkcommon` | `dtkcommon` | `libdtkcommon-dev`, `libdtkdata` |
| `dtklog` | `dtklog` | `libdtk6log`, `libdtk6log-dev` |
| `dtkcore` | `dtkcore` | `libdtk6core`, `libdtk6core-dev`, `libdtk6core-bin` |
| `dtkgui` | `dtkgui` | `libdtk6gui`, `libdtk6gui-dev` |
| `dtkdeclarative` | `dtkdeclarative` | `libdtk6declarative`, `libdtk6declarative-dev`, QML modules |
| `dtkwidget` | `dtkwidget` | `libdtk6widget`, `libdtk6widget-dev` |
| `dde-api` | `dde-api` | `dde-api`, `dde-api-dev` |
| `dde-daemon` | `dde-daemon` | `dde-daemon` and service binaries |
| `dde-app-services` | `dde-app-services` | `dde-dconfig-daemon`, `dde-dconfig-editor` |
| `dde-qt-dbus-factory` | `dde-qt-dbus-factory` | `libdframeworkdbus2` replacement, Qt 6 build |
| `deepin-qt6integration` | `dde-qt6integration` | Qt 6 platform theme/style/icon plugins |
| `dde-qtplatform-plugins` | `dde-qtplatform-plugins` | `dde-qt6xcb-plugin` |
| `dde-shell` | `dde-shell` | `dde-shell`, `libdde-shell`, `libdde-shell-dev` |
| `dde-session` | `dde-session` | `dde-session` |
| `dde-session-shell` | `dde-session-shell` | lock screen and greeter |
| `dde-launchpad` | `dde-launchpad` | `dde-launchpad` |
| `dde-control-center` | `dde-control-center` | `dde-control-center` |
| `dde-file-manager` | `dde-file-manager` | file manager, desktop, libraries |
| `util-dfm` | `util-dfm` | `libdfm6-io`, `libdfm6-mount`, `libdfm6-search`, dev packages |
| `treeland-protocols` | `treeland-protocols` | Wayland protocol headers |
| `treeland` | `treeland` | `treeland` |
| `dde-wlroots` | `dde-wlroots` | `dde-wlroots` |
| `ddm` | `ddm` | `ddm` |
| `dde-seatd` | `dde-seatd` | `dde-seatd` |
| `deepin-desktop-theme` | `deepin-desktop-theme` | theme packages |
| `deepin-icon-theme` | `deepin-icon-theme` | icon themes |
| `deepin-wallpapers` | `deepin-wallpapers` | wallpaper packages |
| `deepin-desktop-schemas` | `deepin-desktop-schemas` | GSettings schemas and override tool |
| `deepin-desktop-base` | `deepin-desktop-base` | version and base data |
| `deepin-pdfium` | `deepin-pdfium` | `libdeepin-pdfium`, dev package |
| `mpris-qt6` | `qt6mpris` | `libmpris-qt6`, `libmpris-qt6-dev` |
| `startdde` | `startdde` | X11 session starter |
| `deepin-desktop-full` | `deepin-desktop-full` | metapackage |

Applications follow the same version as the overlay (`deepin-terminal`,
`deepin-movie-reborn`, `deepin-album`, `deepin-image-viewer`,
`deepin-camera`, `deepin-compressor`, `deepin-calculator`,
`deepin-log-viewer`, `deepin-boot-maker`, `deepin-diskmanager`,
`deepin-font-manager`, `deepin-system-monitor`, `deepin-downloader`,
`deepin-draw`, `deepin-editor`, `deepin-music`, `deepin-reader`,
`deepin-gomoku`, `deepin-lianliankan`).

## 6. Ubuntu-specific deviations

These are intentional and must not be copied back into the overlay:

- **Qt 6 from the archive.** Ubuntu 26.04 Qt 6 is the only Qt. No Qt
  packages are built or replaced.
- **DTK 6 only.** DTK 5 and Qt 5 applications are not part of DDE 6.3.
- **Debian multiarch paths.** Libraries go to `/usr/lib/<multiarch>`;
  systemd units to `/usr/lib/systemd`; udev rules to `/usr/lib/udev`. Do not
  force Gentoo's `lib64` layout in Debian packages.
- **`dde-qt-dbus-factory` is rebuilt as Qt 6.** Ubuntu's archive package is
  Qt 5; the Qt 6 build supersedes it for users of this repository.
- **`lightdm-qt6` only builds the Qt 6 client library**, not the LightDM
  daemon.
- **Treeland Vulkan renderer is disabled on Qt 6.10.** It requires Qt 6.11
  APIs; the Ubuntu package configures `-DWAYLAND_VULKAN_RENDERER=OFF`.
- **X11 compositor.** The X11 meta currently recommends Ubuntu's
  `kwin-x11`; `deepin-kwin` is not packaged.
- **Go vendoring.** `dde-api`, `dde-daemon`, `startdde`,
  `deepin-pw-check` and `deepin-desktop-schemas` carry vendored Go modules
  for offline builds.
- **Distribution.** Binary packages are published from a signed flat APT
  repository in the GitHub Release `repo` tag. The Launchpad PPA is
  historical and no longer updated.

## 7. QA checklist

Before publishing a package:

- [ ] Version matches `dde-overlay`.
- [ ] All Build-Depends are available in Ubuntu 26.04 or in this repository.
- [ ] DTK version floors are present (`>= 6.7.55` for DTK 6 packages).
- [ ] `dpkg-buildpackage -b -us -uc` succeeds on Ubuntu 26.04.
- [ ] `dpkg -i`/`apt install` succeeds in a clean environment.
- [ ] Desktop file, icon, D-Bus service and systemd unit paths are correct
      for Debian.
- [ ] The package is added to `deepin-desktop-full` only after it is
      published.
- [ ] Public signing key and `InRelease` verify with `gpg --verify`.

## 8. Acknowledgements

- **Deepin / UnionTech** for DDE, DTK and the application sources:
  https://github.com/linuxdeepin
- **Fedora DDE Remix** for the Qt 6 port, treeland/ddm/dde-seatd/portal
  fixes and packaging references: https://github.com/Fedora-Remix-DDE
- **Gentoo DDE contributors** for the overlay, patched sources and build
  decisions: https://github.com/Gentoo-deepinDE/dde-overlay
- The Debian and Ubuntu maintainers of Qt 6, DTK dependencies and the
  archive packages this repository builds against.
