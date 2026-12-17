# ubuntu-dde

Debian/Ubuntu packaging for the **Deepin Desktop Environment (DDE) 6.3.x**
stack on Ubuntu 26.04 LTS (`resolute`).

Packages are distributed from a signed APT repository hosted on this
repository's GitHub Release assets. The old Launchpad PPA is no longer used;
Launchpad's build queue was too slow for this dependency chain. The source
packages are still ordinary Debian source packages under `packages/`.

This repository is one half of a two-target project: the same DDE 6.3
sources are packaged for the author's Gentoo system through
`dde-overlay`, and for Ubuntu 26.04 through this repository. It is not an
attempt to mirror or replace the upstream Deepin project pages.

This repository does not contain the desktop source code. It contains the
`debian/` packaging, Ubuntu-specific adjustments and the scripts needed to
build and publish binary packages. When a package needs vendored Go modules
or a source tree with patches already merged, the build-ready snapshot lives
in a standalone per-package repository under
https://github.com/Gentoo-deepinDE (for example `dde-api`).

## Latest update (2026-12-17)

- `dde-control-center` 6.3.0-0ubuntu7 fixes X11 settings visibility (`xcb`
  platform name instead of `x11`), stops sibling avoidance switches from
  toggling each other, asks KWin to reconfigure after `kwinrc` writes, and
  enforces that Stacked window avoidance depends on Collision push.
- `deepin-kwin` 6.1.69-0ubuntu3 adds `07-fallapart-over-scale-close.patch`
  so the loaded Fall Apart effect owns the close animation instead of
  `kwin4_effect_scale` stealing `WindowClosedGrabRole`, and
  `08-multitask-portal.patch` exposing the X11 multitask view as
  `org.gxde.Portal` for AI See: the view stays open during the drag,
  highlights the hovered window, forwards Xdnd enter/position/drop with
  mapped coordinates and the drag icon, and activates the target on mouse
  release.
- New `gxde-k9` 2.0.0-0ubuntu1 supplies the service watchdog required by
  `gxde-ai-see`'s autostart switch; `gxde-ai-see` and `gxde-ai-controller`
  1.0.8~beta3-0ubuntu3 add the `gxde-k9` dependency, apply
  `01-x11-portal-fixes.patch` so the X11 portal fallback works with no open
  windows and skips dde-shell desktop/dock surfaces, and apply
  `02-disable-x11-portal-blur.patch` to turn off the glitchy WM blur mask on
  X11; `03-larger-window-grid.patch` enlarges the portal window-grid tiles
  and constrains/elides long titles.
- `dde-tray-loader` 6.3.0-0ubuntu3 and `dde-shell` 6.3.0-0ubuntu7 carry the
  overlay tray submenu fixes plus post-6.3.0 upstream fixes (media/mail card
  sizing, remote-session switch-user hiding, Wayland display-mode OSD,
  scoped EGL workaround, hover-edge activation and XIO teardown guard).
- `deepin-kwin` 6.1.69-0ubuntu1 and `deepin-image-viewer` 6.1.9-0ubuntu1
  sync the latest official releases; deepin-kwin carries the rebased
  avoidance/slide planner patches.
- `wlr-protocols` 0.0.1-0ubuntu2 updates wlr-output-management to the
  wlroots v4 protocol required by the dde-shell Wayland display-mode OSD.
- `dde-daemon` 6.3.0-0ubuntu6 applies the overlay timezone patch so a missing
  `/etc/timezone` (normal on systemd systems) no longer leaves DConfig
  `timeZone` empty after first start or login.
- `treeland` 0.12.4-0ubuntu6 and `deepin-kwin` 6.1.61-0ubuntu4 carry the
  multi-window avoidance planner: moved windows no longer overlap each other
  when space permits, half/quarter tiled windows slide visibly, and targets
  stay inside the work area with the top edge on-screen.
- `dde-shell` 6.3.0-0ubuntu5 applies the tray popup lifecycle patch from
  `dde-overlay` 6.3.0-r5 and fixes the dock disappearing after lock,
  suspend/wake or a VT switch.  Layer-shell surfaces are rebound to the new
  output instead of closing the panel window, the wl_surface is recreated
  before `reinit()` on Qt 6.12, and the dock keeps `Screen.width` on the
  Window so the three-island and fashion layouts no longer collapse to width
  1 after the temporary placeholder screen.

## Latest update (2026-12-16)

- `deepin-kwin` 6.1.61-0ubuntu3, `treeland` 0.12.4-0ubuntu5 and
  `dde-control-center` 6.3.0-0ubuntu5 add window avoidance and slide effects
  for normal windows on the same output.  **Tiling-like avoidance** (not
  window tiling: no tiling/maximize state changes and no saved layout) is
  built on *collision push*: collision push pushes overlapping windows
  during interactive move/resize, restoring them when the dragged window
  moves away and keeping them in place on commit; *stacked window avoidance*
  depends on collision push and slides only the windows stacked above a
  raised window aside with a fast critically damped spring and leaves them
  there while the foreground window stays still.  The two switches are
  listed with collision push first and can be enabled together.  A separate
  **Slide Effects** section provides mutually exclusive *slide front*
  (back-to-front: the raised window slides out from under covering windows
  and back) and *slide back* (front-to-back: covering windows slide aside
  and back behind the raised window) modes using KWin Slide Back geometry
  (20px gap, nearest side) with a quick continuous out-and-back animation;
  slide front/back and stacked avoidance keep windows inside the work area
  and avoid other normal windows, and slide effects are mutually exclusive
  with both avoidance switches.  Control Center groups the avoidance
  switches under a subpage with a master switch (collision push first) and
  ships translations for every locale; the dde-daemon timezone patch is
  applied accordingly on the Gentoo side; Treeland matches
  the active workspace by workspace ID and its
  `15-disable-blur-during-close-shatter.patch` removes the leftover blurred
  backdrop during the close-shatter effect.  The displayed `--version`
  string of both binaries is suffixed with `-halcyon_rain`, and `treeland`
  now supports `--version`.
- New `gxde-ai-core` 1.0.3~beta2-0ubuntu1 and `gxde-ai-see`
  1.0.8~beta3-0ubuntu1 packages: GXDE AI Core plus the DTK 6 port of GXDE
  AI See from `Gentoo-deepinDE/gxde-ai-see` tag `1.0.8-beta3-dtk6`.  The
  UI is ported from GXTK 7 / GxdeBerneseQt6 / dtk2widget to DTK 6
  (`org.deepin.dtk`, `D.DialogWindow`, `D.ApplicationWindow`,
  `D.TitleBar`, `dtk6widget`, `DPlatformHandle`); the Java memory manager
  is built in runtime mode with OpenJDK 21 and no GraalVM download.  With
  thanks to the GXDE OS Team, whose GXDE desktop is a community Qt 6
  implementation of the classic Deepin 15 (DDE 15) experience.
- Official Deepin/DTK sync (all built and installed in the build chroot):
  `dtkcommon`, `dtklog`, `dtkcore`, `dtkgui`, `dtkwidget`,
  `dtkdeclarative`, `dde-qtplatform-plugins`, `deepin-qt6integration`
  6.7.57, `deepin-desktop-base` 2026.12.10, `dde-file-manager` 6.6.15,
  `deepin-camera` 6.5.52, `deepin-system-monitor` 6.5.53,
  `deepin-album` 6.0.72, `deepin-reader` 6.6.7 and
  `deepin-image-viewer` 6.1.8.  `deepin-album` carries
  `01-ffmpeg8-chlayout.patch`; obsolete image-viewer and
  system-monitor patches were dropped.
- `deepin-camera` 6.5.52-0ubuntu1 carries the same five overlay patches
  for CMake 4, FFmpeg 8 removed symbols (without linking libavcodec),
  C23 prototypes, `FF_PROFILE_*` aliases and `AVChannelLayout` plus
  `va/va_x11.h`.
- `dde-qtplatform-plugins` 6.7.57-0ubuntu1 uses an augmented orig tarball
  that vendors the Qt 6.10.2 xcb private headers under
  `xcb/libqt6xcbqpa-dev/6.10.2`; see `debian/README.source` in that
  package.
- `dde-control-center` 6.3.0-0ubuntu4 adds `10-window-effect-switches.patch`:
  Treeland effect switches for drag translucency, Wobbly Windows and
  close shatter, X11 `fallapart` load/unload, QML switch page and
  zh_CN/zh_TW/zh_HK translations.
- `treeland` 0.12.4-0ubuntu4 carries the updated
  `13-window-effects-and-gxde-portal.patch`: drag translucency, Wobbly
  Windows, close shatter and the GXDE AI See portal (`org.gxde.Portal`)
  proxied through `treeland-sd` on the session bus, with native drop
  redirection and Qt Quick hover-leave suppression so drops reach the
  hovered window.

## Latest update (2026-12-15)

- `treeland` 0.12.4-0ubuntu3 syncs Ubuntu to the treeland-enhanced 0.12.4
  snapshot from the Gentoo overlay and carries the blur-region rectangle
  cap fix (512 instead of 64, so the three rounded dock islands no longer
  fall back to a bounding-box blur across the gaps), plus
  `11-round-xwayland-undecorated-windows.patch` so managed frameless or
  client-decorated X11 windows (such as QQ) get the compositor corner
  radius even without a server-side decoration item, and
  `12-round-undecorated-wayland-toplevels.patch` so undecorated Wayland
  toplevels without client-side shadow margins (such as Clash Verge with
  decorations disabled) are rounded as well.  Rebuilt against the patched
  dde-wlroots below so the bundled wlroots accepts compressed Intel Xe
  DMA-BUFs.
- `dde-wlroots` 0.20.2-0ubuntu3 syncs to the 0.20.2-9bb37ab snapshot
  (needed by treeland 0.12.4 for `wlr_output_cursor_in_fence_supported`)
  with the Wayland floor relaxed for Ubuntu 26.04's wayland 1.24 /
  wayland-protocols 1.47 and `02-dmabuf-allow-compressed-size.patch`.
  The wlroots `lseek` stride * height check now only applies to linear or
  implicit DMA-BUFs; with Intel Xe compressed modifiers on small buffers
  the GEM allocation is smaller than stride * height, and rejecting the
  valid Xwayland buffer produced a Wayland protocol error that exited
  Xwayland and killed X11 clients such as QQ.
- `dtkdeclarative` 6.7.56-0ubuntu5 carries the complete Gentoo overlay
  patch set: per-region blur activation (`01-behind-window-blur-activate`),
  Qt 6.12 palette/vulkan-header fixes and the null scene-graph guard.
- `dde-default-settings` 1.0.2 installs its DConfig overrides under
  `/usr/share/dsg/configs/overrides/` where dde-dconfig actually reads
  them, restoring the Macaron theme, dock and XSettings defaults.
- `dde-api` 6.3.0-0ubuntu4 installs the `LocaleHelper1` D-Bus systemd
  alias, `deepin-api-tmpfiles.conf`, and moves the device polkit rule to
  `/usr/share/polkit-1/rules.d`.
- `deepin-compressor` 6.5.43-0ubuntu2 adds
  `/etc/ld.so.conf.d/deepin-compressor.conf` for its plugin directory;
  `deepin-kwin` 6.1.61-0ubuntu2 depends on `kglobalacceld` so
  `dde-fakewm.service` can activate `plasma-kglobalaccel.service`;
  `dtkdeclarative` 6.7.56-0ubuntu3 carries the null scene-graph context
  blur guard.
- `deepin-desktop` 6.3.1 adds `dde-calendar`,
  `dde-wirelesscasting-plugin`, `deepin-theme-macaron` and
  `deepin-xdgicon-convert`; `ubuntudde-desktop` 6.3.8 also pulls in the
  four optional live wallpapers, `treeland-wayland-session`,
  `deepin-anything` and `deepin-fcitx5configtool-plugin`.
- New `deepin-anything` 7.1.3 (DKMS `vfs_monitor` module plus server and
  D-Bus index services, built against the Ubuntu 7.0 kernel headers) and
  `deepin-fcitx5configtool-plugin` 6.1.0.
- `dde-daemon` 6.3.0-0ubuntu5 installs the polkit action files missing from
  the Ubuntu source snapshot: `backlight-helper`, `display`, `airplane`,
  `bluetooth`, `gesture`, `greeter`, `imageeffect`, `lockservice`,
  `swapschedhelper`, `timedate` and `uadp`.  Without the backlight policy
  polkitd returned "Action org.deepin.dde.backlight-helper.doAction is not
  registered" and the brightness slider had no effect.
- `deepin-pw-check` 6.1.0-0ubuntu3 installs its polkit policy and depends on
  `polkitd` instead of the removed `policykit-1` package name.
- `dde-file-manager` 6.6.13-0ubuntu7 syncs the remaining desktop-plugin
  fixes from the Gentoo overlay, including `04-wait-valid-screens.patch`
  so ddplugin-core waits for valid screens before building the desktop
  frame (fixes missing desktop context menu and wallpaper updates), plus
  the centralized DPF event converter, executable trash script and
  property-dialog helper fixes.
- `dde-wallpaper` 1.0.0-0ubuntu2 no longer enables the static wallpaper
  helper and masks it; the dde-shell desktop plugin owns the desktop
  background and input, so the helper no longer swallows right-clicks.
- `deepin-image-viewer` 6.1.7-0ubuntu2 restores the null-device guard in
  the libraw QImageIOPlugin (`02-raw-plugin-null-device.patch` from the
  Gentoo overlay).  Without it `QImageReader::supportedImageFormats()`
  segfaults inside `QImageIOPlugin::capabilities()`, which took down
  `dde-file-manager`'s clipboard handler and crash-looped `dde-shell`,
  leaving the dock and launcher missing.
- `dde-launchpad` 6.3.0-0ubuntu3 depends on `libappstreamqt3`, fixing the
  launcher applet failing to load its shared library.
- Re-signed repository index refreshed with both fixes.

## Latest update (2026-12-14)

- Rebuilt the 2026-12-13 Fedora DDE Remix and official Deepin 6.3 drop for
  Ubuntu 26.04: `dde-shell` 6.3.0-0ubuntu4, `dde-session-shell` 6.3.0,
  `dde-session-ui` 6.1.0, `dde-services` 6.3.0, `dde-control-center`
  6.3.0-0ubuntu3, `dde-file-manager` 6.6.13-0ubuntu6 (Wayland completer
  fix), `dde-calendar` 6.6.13, `deepin-screensaver` 6.6.0,
  `deepin-calculator` 6.6.1, `deepin-compressor` 6.5.43,
  `deepin-pw-check` 6.1.0, `deepin-image-viewer` 6.1.7,
  `deepin-icon-theme` 2026.12.10 and `deepin-desktop-theme` 1.2.0.
- New `deepin-wallpapers-classic` 1.0 ships the historical Deepin 15/20/23
  wallpapers and the UOS Home extras alongside the current set.
- `dde-appearance` 6.3.0-0ubuntu5 normalizes stale font ids through
  fontconfig at startup.
- `deepin-reader` gains OFD support through the new `librofd-ffi` 0.4.0.
- The APT repository is republished from the locally rebuilt binaries; the
  source packages keep the same patch and snapshot rules as `dde-overlay`.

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
sudo apt install ubuntudde-desktop
```

The repository is flat (`Suites: ./`) and is signed by the dedicated key
`826EAE7AE08107D78BB3BCF83C8ECB0500F2DCC5`. The public key is committed as
`repo-tools/ubuntu-deepinde.gpg`; the private key is not in this repository.
The earlier `11E38F41438658CA4937BA2D9E946C31AAF00906` key is retired; existing
installs need to re-run the key install command above once.

Every publish replaces the assets in the rolling `repo` release. Do not
delete that release; the URL above is the stable APT source.

## Ubuntu release support

Supported: **Ubuntu 26.04 LTS (`resolute`) only**.

The APT source is the `repo` release. Its `Release` file records
`Suite: resolute` and `Version: 26.04`. Other Ubuntu series are not supported
yet and are not built or published.

Support policy:

- The repository is supported while Ubuntu 26.04 is supported (until the
  Ubuntu archive reaches EOL).
- At EOL publishing stops, the release notes are marked archived, and the
  `repo` tag may be deleted after a short grace period so existing users can
  still upgrade or pin.
- Deleting the tag is destructive for anyone still using it. Announce the
  deletion before removing the assets.
- Qt 6 always comes from the Ubuntu 26.04 archive. Do not pin a Qt minor;
  treeland's Vulkan renderer feature-detects Qt >= 6.11.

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
GPG_KEY=826EAE7AE08107D78BB3BCF83C8ECB0500F2DCC5 \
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

## Acknowledgements

- **Deepin / UnionTech** for DDE, DTK and the application sources:
  https://github.com/linuxdeepin
- **GXDE OS Team** for GXDE AI See and GXDE AI Core, ported here from
  GXTK 7 / dtk2widget to DTK 6.  GXDE is a community Qt 6 implementation
  of the classic Deepin 15 (DDE 15) desktop; thank you for the
  applications and for keeping that desktop experience alive:
  https://github.com/GXDE-OS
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
