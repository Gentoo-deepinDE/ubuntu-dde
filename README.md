# ubuntu-dde

Debian/Ubuntu packaging for the **Deepin 27 Desktop Environment (DDE)
6.3.x** stack on Ubuntu 26.04 LTS (`resolute`).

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

## Target stack

| Component | Choice |
|---|---|
| Release line | Deepin 27 community DDE 6.3.x |
| Distribution | Ubuntu 26.04 LTS (`resolute`) only |
| Toolkit | Ubuntu archive Qt 6, DTK 6.7.57 |
| X11 session | LightDM + `dde-session` + `dde-shell` + `deepin-kwin` |
| Wayland session | `ddm` + `treeland` + `dde-shell` |

## Features and how they work

### Window effects (Control Center → Personalization → Window Effects)

X11 uses `deepin-kwin`, Wayland uses `treeland`. The same Control Center page
exposes the switches on both platforms, with translations for the shipped
locales.

| Feature | X11 (`deepin-kwin`) | Wayland/Treeland | Notes |
|---|---|---|---|
| Wobbly windows | Built-in `wobblywindows` KWin effect loaded/unloaded through `org.kde.kwin.Effects` | Compositor wobble effect; DConfig key `effectWindowWobble` | State reflects the real effect state |
| Window close shatter (Fall Apart) | `07-fallapart-over-scale-close.patch` gives the loaded Fall Apart effect ownership of the close animation instead of `kwin4_effect_scale` grabbing `WindowClosedGrabRole` | Close-shatter effect; `15-disable-blur-during-close-shatter.patch` stops the full-size blurred backdrop lingering behind the shards | `effectWindowCloseShatter` on Treeland; X11 loads/unloads `fallapart` |
| Collision push | `kwinrc` `[Windows]` `WindowCollisionPush` | DConfig `effectWindowCollisionPush` | Pushes overlapping windows during interactive move/resize |
| Stacked window avoidance | `kwinrc` `[Windows]` `WindowStackedAvoidance` | DConfig `effectWindowStackedAvoidance` | Depends on Collision push |
| Slide front | `kwinrc` `[Windows]` `WindowSlideFront` | DConfig `effectWindowSlideFront` | Back-to-front slide out-and-back |
| Slide back | `kwinrc` `[Windows]` `WindowSlideBack` | DConfig `effectWindowSlideBack` | Front-to-back slide aside-and-back |
| Per-window drag translucency | — | Treeland effect (`effectWindowDragTranslucency` in DConfig) | Applies only while a window is dragged |

**Window avoidance and slide effects** are built on a bounded global
candidate-grid planner shared by Treeland and deepin-kwin:

- *Collision push* moves overlapping normal windows during an interactive
  move/resize. Targets are clamped to the output work area, stop at pinned
  edges, are restored when the dragged window moves away, and stay in place
  when the drag is committed.
- *Stacked window avoidance* depends on collision push. It slides only the
  normal windows stacked above a raised window aside with a fast critically
  damped spring, leaving the foreground window still.
- *Slide front* slides the raised window out from under covering windows and
  back to its original place; *slide back* slides covering windows aside and
  back behind the raised window. Both use KWin Slide Back geometry (20 px
  gap, nearest side) with a quick continuous out-and-back animation.
- Slide front/back, stacked avoidance and collision push choose among all
  four sides using the work area and other normal windows as obstacles, so
  windows stay on screen (the top edge never leaves the display) and avoid
  landing on each other when space permits.
- Slide front and slide back are mutually exclusive with each other and with
  the avoidance switches. The Control Center page enforces the dependency
  (enabling Stacked avoidance also enables Collision push; disabling
  Collision push disables Stacked avoidance) and ignores QML binding echo
  events so one switch never toggles its sibling.
- On X11 the switches write `kwinrc` and immediately call KWin's
  `reconfigure` D-Bus method. On Treeland they write the DConfig keys and
  Treeland matches the active workspace by workspace ID rather than list
  index.
- `deepin-kwin` and `treeland` binaries report `--version` with their
  package version and carry the shared planner patches.

**Close shatter:** on X11 the Fall Apart effect is selected from the effect
page and `07-fallapart-over-scale-close.patch` guarantees it wins the
close-animation grab over Scale. On Treeland the close-shatter effect is
controlled by `effectWindowCloseShatter`; `15-disable-blur-during-close-shatter.patch`
removes the leftover blurred backdrop while the shards animate.

**Drag translucency and wobble on Treeland** are implemented in
`treeland` 0.12.5-0ubuntu1 by `13-window-effects-and-gxde-portal.patch`,
which also carries the AI See portal below.

### GXDE AI See portal (“大爆炸” / big bang)

The portal is a window overview opened by dragging content to the “传送门”
zone of GXDE AI See (`gxde-ai-see`). Hovering a window tile and releasing
performs a native drop into that window, not a clipboard paste. It is
implemented for **both** compositors:

- **Wayland / Treeland (primary):** `treeland` 0.12.5-0ubuntu1 carries the
  portal in `13-window-effects-and-gxde-portal.patch`. `treeland-sd`
  registers `org.gxde.Portal` on the desktop session bus and proxies it to
  `org.deepin.Compositor1` on the system bus, exposing
  `DragStarted`/`DragEnded`/`PortalDropped`/`PortalClosed`/
  `FullscreenChanged`, `BeginPortal`/`CancelPortal`/`ListWindows`/
  `GetLayout`. Treeland renders the exploded window overview, redirects
  native drops to the hovered window, and filters synthesized Qt Quick
  hover-leave events while the portal is active.
- **X11 (`deepin-kwin`):** `deepin-kwin` 6.1.69-0ubuntu3 adds
  `08-multitask-portal.patch`. It reuses KWin's multitask view and exposes
  it as `org.gxde.Portal` on the session bus. While dragging, a full-screen
  `InputOnly`/`XdndAware` overlay forwards `XdndEnter`/`XdndPosition`/
  `XdndDrop` (with coordinates mapped from the tile to the target client
  window and the original source ID) and highlights the hovered tile. The
  view stays open until mouse release/drop; the drag icon stays visible
  (unmanaged/override-redirect windows are painted, including the Qt drag
  icon), `XdndFinished` is delayed by 250 ms so the target can fetch
  selection data, and the target is activated on drop. A small start
  movement gate (18 px) prevents selecting the tile under the AI See panel
  by accident, and there is no hover-dwell auto-switch on X11.

### GXDE AI See (“小埃同学”)

`gxde-ai-see` 1.0.8~beta3-0ubuntu7 (with `gxde-ai-controller` and
`gxde-ai-core` 1.0.3~beta2) is the DTK 6 port of GXDE AI See
(`Gentoo-deepinDE/gxde-ai-see`). It provides the always-available panel,
portal/big bang, staging area, content factory, todo list and chat/tray,
plus the Java memory manager.

- The portal panel and exploded overview use a crisp translucent background
  on both X11 and Wayland/Treeland: the WM blur mask is disabled in
  `PortalPanel::updateBlur()` on both platforms because it caused display
  glitches on both.
- The AI See application, tray and Web UI use the character-in-box logo,
  while the 传送门 desktop entry uses its own dedicated portrait icon
  (snapshot `1.0.8-beta3-dtk6-r4`).
- The X11 portal fallback works even with no other open windows and excludes
  `dde-shell` desktop/dock surfaces from the window grid; the portal window
  grid uses larger tiles and elides long titles.
- `gxde-k9` 2.0.0-0ubuntu1 keeps the daemon alive; the application toggle
  can disable autostart/keep-alive. The Java memory manager is built in
  `runtime` mode with OpenJDK 21 and no GraalVM download.

### Dock modes, notification and tray behaviour

The fourth dock mode, `DeepinV23Beta2 Fashion Mode` (`DockFashionAlignment`
value 3; the three-island layout), is built into `dde-shell` 6.3.1-0ubuntu1:

- Three separate rounded floating islands (left, center, right) replace the
  single dock pill. Each island owns its blur region, content clipping,
  hover spotlight and rounded border. The right island stacks the tray icons
  above the clock; the datetime plugin is told to use a one-row height so
  time and date share a line. Every task stays on the dock and icons shrink
  to fit instead of moving to an overflow popup. Top and bottom positions
  are supported.
- Select it from Control Center → Personalization → Desktop and Taskbar →
  Mode → `DeepinV23Beta2 Fashion Mode`, or from the dock context menu.
  Restart `dde-shell@DDE.service` after changing `dde-shell` or
  `dde-tray-loader`.
- Notification bubbles are moved up by 8 px so they do not overlap the
  floating dock; the bubble keeps its card background instead of enabling a
  window-wide blur.
- `dde-tray-loader` 6.3.1-0ubuntu1 and `dde-shell` 6.3.1-0ubuntu1 include the
  recursive DBusMenu loader, action/submenu lifetime fixes, submenu
  alignment and retraction, and popup geometry sync, plus post-6.3.0 tray
  fixes (media card layout/fonts, hiding switch-user in remote sessions,
  mail card metrics).
- `dde-shell` 6.3.1-0ubuntu1 follows the Fedora Remix `fix/crash` branch and
  retains layer-shell output-removal survival, wl_surface recreation on
  Qt 6.12, solid dock background/keep-showing options, and the display-mode
  OSD over wlr-output-management/Treeland output-group protocols
  (`wlr-protocols` 0.0.1-0ubuntu2 provides the wlroots v4 protocol).

### Ubuntu packaging details

- `dde-control-center` 6.3.1-0ubuntu1 replaces the old patch series with the
  merged `Gentoo-deepinDE/dde-control-center` `6.3.1` snapshot and adds
  `dde-security-question-helper` (built with `libcrypt-dev` and DTK Gui).
- `dde-daemon` 6.3.1-0ubuntu1 consumes the merged snapshot with accounts
  security-question support, audio event fixes, the missing-`/etc/timezone`
  fallback and the timezone/wallpaper/config fixes.
- `dde-api` 6.3.1-0ubuntu1 consumes the merged snapshot (Gentoo `locale.gen`
  matching and the go-lib gdk-pixbuf-xlib fix).
- `dde-file-manager` 6.6.16-0ubuntu1 consumes the merged `6.6.16` snapshot
  and installs `org.deepin.ds.folderprovider.filemanager.so`.
- `dde-qtplatform-plugins` 6.7.57-0ubuntu1 uses an augmented orig tarball
  that vendors the Qt 6.10.2 xcb private headers under
  `xcb/libqt6xcbqpa-dev/6.10.2`.
- Ubuntu-specific fixes already present: `deepin-pw-check` installs its
  polkit policy and depends on `polkitd`; `deepin-compressor` adds its
  plugin directory to `/etc/ld.so.conf.d`; `deepin-kwin` depends on
  `kglobalacceld`; `dde-default-settings` installs DConfig overrides under
  `/usr/share/dsg/configs/overrides/`; `dde-file-manager` includes the
  wait-for-valid-screens desktop-frame fix; `deepin-image-viewer` restores
  the libraw null-device guard; `dde-launchpad` depends on
  `libappstreamqt3`.

### Treeland quick settings

The Treeland quick-settings panel uses DDE D-Bus services and tray plugins
provided by the standard packages:

| Quick setting | Provider | Behavior |
|---|---|---|
| Brightness / color temperature | `dde-session` (`dde-treeland-display`) | Exports `org.deepin.dde.Display1` on the session bus (monitors, primary output, brightness and color temperature) for the Treeland session |
| Eye comfort | `dde-tray-loader` (`libeye-comfort-mode.so`) | Loaded on Wayland/Treeland as well as X11; toggles the color-temperature filter through the control-center plugin |
| Wireless casting | `dde-control-center` (`dde-wirelesscasting-plugin`) + `deepin-network-displays` | Control-center built with `ENABLE_WIRELESS_CASTING=ON`; the panel lists `com.deepin.Cooperation.NetworkDisplay`, provided on Ubuntu by the `deepin-network-displays` package in this repository; the plugin stays hidden upstream when the host lacks video encoders or Wi-Fi P2P |

### Language and region switching

Control Center keeps the display language and regional format consistent when
a language is selected under **Time and date → Language and region**:

| Setting | Storage | Behavior |
|---|---|---|
| Display language | System `/etc/locale.conf` (written through `LocaleHelper.SetLocale()`, with `/etc/default/locale` pointing to it) and the Accounts user `Locale` property | Changes UI translations after the next login; both X11 and Wayland/Treeland sessions read the system locale |
| Regional format | DConfig `org.deepin.region-format` (`localeName`, `languageRegion`, `country`, date/time/numeric/currency formats, first day of week) | Read by the tray datetime plugin, calendar and Control Center |
| `LC_*` categories | System `/etc/locale.conf` at session start | `dde-session` normalizes unset categories from system `LANG`; per-user `~/.config/locale.conf` is not used for the session locale |
| System default | `/etc/locale.conf` | Single source for X11, Wayland/Treeland, greeter and system services |

Changing the display language updates the system locale and resets the default
regional format, area and language entries to the new language's region, so
selecting US English switches date/time formats to `en_US` instead of leaving
the previous language's format active.  The regional format can still be
customized independently afterwards.

### Deepin Picker, EchoFlow and network displays

These Deepin applications are packaged from the shared
`Gentoo-deepinDE` snapshots, with no Debian patch series:

| Package | Version | What it provides |
|---|---|---|
| `deepin-picker` | 6.0.12-0ubuntu1 | Qt 6 / DTK 6 screen color picker with RGB/HEX clipboard output, desktop entry, scalable icon, translations, manuals and the `com.deepin.Picker` D-Bus activation service |
| `deepin-echoflow` | 0.2.12-0ubuntu1 | Offline Fcitx5 voice input: `echoflow-service`, `echoflow-ui`, the `libechoflow.so` Fcitx5 addon, desktop entry, icon and per-user systemd units. Speech model weights are downloaded from the settings UI. The package postinst enables and restarts the services for active local graphical sessions and runs `fcitx5-remote -r` to reload Fcitx5 |
| `deepin-network-displays` | 0.90.5-0ubuntu1 | `com.deepin.Cooperation.NetworkDisplay` D-Bus daemon, user systemd unit, service-trigger metadata and translations backing the wireless-casting panel; built with `-Dfirewalld_zone=false` |

EchoFlow and network displays install their systemd user units under
`/usr/lib/systemd/user`, and the network-displays snapshot has the overlay
install-path and NetworkManager cast fixes merged.  EchoFlow records through
`pw-record` from `pipewire-bin` and builds with `-DECHOFLOW_CPU_TARGET=x86-64-v3`.
`ubuntudde-desktop` 6.3.10 pulls in all three packages.

### Deepin Terminal image display

`deepin-terminal` 6.6.0-0ubuntu9 consumes the shared snapshot tag `6.6.0`
(no Debian patch series) and ports image display to the rewritten
`DTerminal*` widget:

| Capability | Behavior |
|---|---|
| Kitty graphics protocol (primary) | APC `G` transmit/display/place/delete/query; chunked uploads (`m=1`/`m=0`), direct stream (`t=d`), temporary file (`t=t`) and regular file (`t=f`) media for RGB/RGBA/PNG (`f=24/32/100`), optional zlib (`o=z`), source rectangles and scaling (`x/y/w/h/c/r`), pixel offsets (`X/Y`), z-order (`z`, drawn below or above text), opacity (`A`), placement/image ids (`p/i/I`) and cursor policy (`C`) |
| Sixel | DCS `q` parser with raster attributes, palette colors, `!` repeats and `$`/`-` movement; text written over a Sixel area clears it and Sixel placements scroll with the screen |
| Scrollback and redraw | Placements track scrolling, including into scrollback, stay anchored across window resize and line reflow and its scrollback history, and only move with the active scroll region (DECSTBM, insert/delete lines); drawings are clipped to their placement cell rectangle and the terminal grid, can be redrawn below or above text, and scale with terminal font size changes (including Ctrl+wheel zoom) |
| Terminal queries | Primary DA advertises Sixel (`CSI ?62;1;4c`); `CSI 14t`/`16t`/`18t` report text-area pixels, cell pixels and character size; the PTY `winsize` carries `ws_xpixel`/`ws_ypixel` (updated on resize and font change) so `kitten icat` detects the window size |

The 6.6.0 snapshot merges the overlay pixel-size reporting, graphics
placement/scroll/erase hooks, Kitty APC and Sixel rendering, TUI mouse-mode
signal wiring, natural-layout text rendering without clipping wide Nerd Font
fallback glyphs, and Kitty placement aspect/scaling fixes; `libchardet-dev`
and `libchardet1` are no longer needed by the package.

Examples inside Deepin Terminal:

```bash
kitty +kitten icat ~/Pictures/example.png    # Kitty graphics protocol
viu -h 20 ~/Pictures/example.png              # Kitty-capable image viewer
magick ~/Pictures/example.png sixel:-         # Sixel output
```

## Recent updates (last five days)

### 2026-12-29 — Font clipping, system locale, DDM seat and Treeland wallpaper fixes

- `deepin-terminal` 6.6.0-0ubuntu9 consumes the updated `6.6.0` snapshot and
  draws natural-layout text with `Qt::TextDontClip`, so wide Nerd Font
  fallback icons no longer truncate trailing characters in fastfetch key
  labels.
- Language switching is system-wide: `dde-daemon` 6.3.2-0ubuntu2 updates the
  system locale through `LocaleHelper.SetLocale()` and reads the system
  locale file first. `dde-session` 6.3.2-0ubuntu3 reads `/etc/locale.conf`
  (fallback `/etc/default/locale`) on both X11 and Wayland/Treeland,
  normalizes `LANGUAGE` and `LC_*` from the system `LANG`, and no longer uses
  per-user `~/.config/locale.conf` for language. `dde-api` 6.3.2-0ubuntu2
  adds locale-helper write permissions for `/etc/locale.conf` and
  `/usr/lib/locale`.
- `dde-seatd` 0.9.3-6 adds `ReadWritePaths=/run` to `dde-seatd.service`,
  fixing socket creation under `ProtectSystem=strict` on newer systemd and
  the resulting DDM startup crash.
- `dde-control-center` 6.3.2-0ubuntu2 depends on `qml6-module-qtmultimedia`.
  `WallpaperPreviewItem.qml` imports QtMultimedia; without that QML module the
  Personalization plugin failed with `MainObjErr`, hiding the Wallpaper page
  and making the Treeland background impossible to change.
- `treeland` 0.12.5-0ubuntu4 waits in `treeland.sh` for a render-capable DRM
  card with a connected display before probing the renderer. On hybrid GPU
  systems (Intel xe + NVIDIA) DDM can start Treeland before the xe driver has
  finished probing; starting with only the secondary GPU or `simpledrm` made
  Treeland fall back to pixman and the login screen never appeared.
- `treeland` 0.12.5-0ubuntu5 repairs stale wallpaper output entries when an
  output is renamed (for example `eDP-1` to `eDP-2` after a kernel/graphics
  update). Treeland now reconciles active outputs after loading or refreshing
  the user config and when wallpaper clients connect or set a wallpaper, so the
  Control Center wallpaper map is populated and selecting a wallpaper applies
  again. The installed Ubuntu user's Treeland config was migrated to add the
  current `eDP-2` entry.
- The Ubuntu 26.04 rootfs is upgraded to these packages and the live ISO is
  rebuilt (`18eb1b47...e6181038`); the signed APT repository `repo` release is
  synchronized with all 338 repository files. The installed Ubuntu system was
  updated to `treeland` 0.12.5-0ubuntu5.

### 2026-12-28 — Deepin Terminal 6.6.0 fixes and DDE 6.3.2 refresh

- `deepin-terminal` 6.6.0 restores the full Kitty graphics protocol in the
  rewritten `DTerminalParser`/`DTerminalScreen` (transmit/display/place/delete,
  chunked base64 uploads, file media safeguards, cropping/scaling, zlib,
  placement scrolling/resize anchoring, opacity, ids and cursor policy) and
  restores natural Nerd Font text layout. TUI mouse reporting now encodes
  right and middle drag motion and button release events correctly.
- Ubuntu packaging rebuilds `deepin-terminal` through `6.6.0-0ubuntu8` with the
  same fixes and refreshes the signed APT repository index.

### 2026-12-27 — DDE 6.3.2 sync

- DDE 6.3.2 core snapshots updated and built for Gentoo and Ubuntu:
  `dde-appearance`, `dde-application-manager`, `dde-control-center`,
  `dde-file-manager`, `dde-launchpad`, `dde-network-core`, `dde-services`,
  `dde-session`, `dde-session-shell`, `dde-session-ui`, `dde-shell`,
  `dde-tray-loader`, `deepin-service-manager`, `dde-calendar`, `deepin-pdfium`,
  `deepin-compressor` and related support packages; `deepin-terminal` 6.6.0
  adopts the rewritten `DTerminal*` widget.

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

### Using the desktop

- **Window effects:** open **Control Center → Personalization → Window
  Effects** to toggle Wobbly windows, close shatter, the avoidance subpage
  (Collision push, Stacked avoidance) and Slide Effects (Slide front, Slide
  back). On X11 changes are written to `kwinrc` and KWin reconfigures
  immediately; on Treeland they go through DConfig.
- **AI See portal:** start `gxde-ai-see --daemon` (or log in with its
  autostart entry), drag a file/text/image over the “传送门” zone, then move
  over a window tile in the exploded overview and release to drop natively
  into that window. Start `gxde-ai-see --show` / `--chat` for the main window.
- **After updates:** restart `dde-shell@DDE.service` when changing
  `dde-shell` or `dde-tray-loader`, and keep `fcitx5` running in the session.
  Restart `treeland` (with `treeland-sd`) or `kwin_x11` when switching
  compositor-side changes.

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
- Wayland/treeland: supported, built from the same packaging chain.
- APT source: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo
- Gentoo overlay: https://github.com/Gentoo-deepinDE/dde-overlay
- Closed-source or authorization-required components (such as the
  proprietary Deepin Browser) are not packaged.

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
