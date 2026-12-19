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

`gxde-ai-see` 1.0.8~beta3-0ubuntu5 (with `gxde-ai-controller` and
`gxde-ai-core` 1.0.3~beta2) is the DTK 6 port of GXDE AI See
(`Gentoo-deepinDE/gxde-ai-see`). It provides the always-available panel,
portal/big bang, staging area, content factory, todo list and chat/tray,
plus the Java memory manager.

- The portal panel and exploded overview use a crisp translucent background
  on both X11 and Wayland/Treeland: the WM blur mask is disabled in
  `PortalPanel::updateBlur()` on both platforms because it caused display
  glitches on both.
- The application, tray, portal desktop entry and Web UI use the new
  rounded AI See logo (snapshot `1.0.8-beta3-dtk6-r2`).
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
| Display language | `LANG` / `LANGUAGE` in `~/.config/locale.conf` and the Accounts user `Locale` property | Changes UI translations after the next login |
| Regional format | DConfig `org.deepin.region-format` (`localeName`, `languageRegion`, `country`, date/time/numeric/currency formats, first day of week) | Read by the tray datetime plugin, calendar and Control Center |
| `LC_*` categories | `~/.config/locale.conf` | Rewritten by `genLocale()` together with the regional format |
| System default | `/etc/locale.conf` | Installer-wide default for system services and the greeter; per-user language changes do not overwrite it |

`dde-control-center` 6.3.1-0ubuntu3 also updates the default regional format,
area and `LC_*` entries to the matching region when the display language is
changed, so selecting US English switches date/time formats to `en_US`
instead of leaving the previous language's format active.  The regional
format can still be customized independently afterwards.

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

`deepin-terminal` 6.5.43-0ubuntu5 consumes the shared snapshot tag
`6.5.43-r4` (no Debian patch series) and adds image display to the vendored
`terminalwidget` library:

| Capability | Behavior |
|---|---|
| Kitty graphics protocol (primary) | APC `G` transmit/display/place/delete/query; chunked uploads (`m=1`/`m=0`), direct stream (`t=d`), temporary file (`t=t`) and regular file (`t=f`) media for RGB/RGBA/PNG (`f=24/32/100`), optional zlib (`o=z`), source rectangles and scaling (`x/y/w/h/c/r`), pixel offsets (`X/Y`), z-order (`z`, drawn below or above text), opacity (`A`), placement/image ids (`p/i/I`) and cursor policy (`C`) |
| Sixel | DCS `q` parser with raster attributes, palette colors, `!` repeats and `$`/`-` movement; text written over a Sixel area clears it and Sixel placements scroll with the screen |
| Scrollback and redraw | Placements track scrolling, including into scrollback, stay anchored across window resize and line reflow and its scrollback history, and only move with the active scroll region (DECSTBM, insert/delete lines); drawings are clipped to their placement cell rectangle and the terminal grid, can be redrawn below or above text, and scale with terminal font size changes (including Ctrl+wheel zoom) |
| Terminal queries | Primary DA advertises Sixel (`CSI ?62;1;4c`); `CSI 14t`/`16t`/`18t` report text-area pixels, cell pixels and character size; the PTY `winsize` carries `ws_xpixel`/`ws_ypixel` (updated on resize and font change) so `kitten icat` detects the window size |

The snapshot merges the overlay patches `01-no-chardet.patch`,
`02-terminal-graphics-protocols.patch`,
`03-terminal-graphics-placement-stability.patch`,
`04-terminal-graphics-keep-scrollback-placements.patch` and
`05-terminal-graphics-clip-and-zoom.patch`; `libchardet-dev` and
`libchardet1` are no longer needed by the package.

Examples inside Deepin Terminal:

```bash
kitty +kitten icat ~/Pictures/example.png    # Kitty graphics protocol
viu -h 20 ~/Pictures/example.png              # Kitty-capable image viewer
magick ~/Pictures/example.png sixel:-         # Sixel output
```

## Recent updates (last five days)

### 2026-12-19 — Deepin Terminal 6.5.43-0ubuntu5: Kitty graphics and Sixel

- `deepin-terminal` 6.5.43-0ubuntu5 consumes the shared snapshot tag
  `6.5.43-r4`, adding Kitty graphics protocol (primary) and Sixel image
  display in the vendored `terminalwidget`, with placements drawn below
  or above text, scrollback-aware scrolling, deletion and query replies,
  DA Sixel advertisement and `CSI 14t`/`16t`/`18t` plus PTY
  `ws_xpixel`/`ws_ypixel` reporting for `kitten icat`. The snapshot
  merges `01-no-chardet.patch`, so `libchardet-dev`/`libchardet1` were
  dropped from the build and runtime dependencies.
- The `6.5.43-r2` snapshot adds `03-terminal-graphics-placement-stability.patch`:
  image placements stay anchored across window resize and line reflow,
  and only scroll with the active scroll region, fixing images drifting
  relative to terminal text (including after insert/delete lines).
- The `6.5.43-r3` snapshot adds `04-terminal-graphics-keep-scrollback-placements.patch`:
  scrollback-anchored placements survive column reflow, so the first
  image printed at shell startup is no longer dropped when the scrollbar
  appears and reflows the terminal.
- The `6.5.43-r4` snapshot adds `05-terminal-graphics-clip-and-zoom.patch`:
  placement anchors are mapped through scrollback reflow, every history
  line is recorded when a placement scrolls the screen, drawings are
  clipped to their placement cell rectangle and the terminal grid, and
  placements scale with terminal font size changes so Ctrl+wheel zoom
  resizes images together with text.
- Verified with `kitty +kitten icat` (stream/file modes, chunked uploads,
  `--place`, `--z-index`), `viu`, ImageMagick Sixel output, window
  resize/reflow, scrollback reflow, placement bounds, Ctrl+wheel zoom
  scaling and scroll-region tests.

### 2026-12-19 — Display language now syncs regional format

- `dde-control-center` 6.3.1-0ubuntu3 consumes the `6.3.1-r2` shared
  snapshot: selecting a new display language in Control Center → Time and
  date → Language and region now also updates the default regional format,
  area, date/time/numeric/currency formats and the `LC_*` entries in
  `~/.config/locale.conf` to the matching region.  Previously only
  `LANG`/`LANGUAGE` changed, so the dock datetime and other regional
  formats could stay in the old language (for example showing Chinese
  `上午 h:mm`/`yyyy/M/d` formats with a US English session).

### 2026-12-18 — Deepin Picker, EchoFlow, network displays and complete metapackage

- New `deepin-picker` 6.0.12-0ubuntu1 consuming the merged
  `Gentoo-deepinDE/deepin-picker` tag `6.0.12` snapshot; installs the Qt 6 /
  DTK 6 color picker, D-Bus service, desktop entry, icon, translations and
  manuals, and adds the package to `ubuntudde-desktop`.
- New `deepin-network-displays` 0.90.5-0ubuntu1 consuming the merged
  `Gentoo-deepinDE/deepin-network-displays` tag `0.90.5` snapshot (with the
  overlay install-path and NetworkManager cast patches merged); installs
  `/usr/bin/deepin-network-display-daemon`, the
  `com.deepin.Cooperation.NetworkDisplay` D-Bus service, its systemd user
  unit, service-trigger metadata and translations.
- New `deepin-echoflow` 0.2.12-0ubuntu1 consuming the merged
  `Gentoo-deepinDE/deepin-echoflow` tag `0.2.12` snapshot with vendored
  CrispASR (5d7d8dd) and ggml (c36dab8) and the Fcitx5 C++20, systemd
  working-directory and Treeland/Wayland capsule patches merged.  The
  postinst enables/starts `echoflow.service` and `echoflow-ui.service` for
  active local graphical sessions and reloads Fcitx5; model weights are
  downloaded from the EchoFlow settings UI.
- `ubuntudde-desktop` 6.3.10 adds `deepin-picker`, `deepin-echoflow` and
  `deepin-network-displays`.

### 2026-12-18 — Quick-settings r1 sync and complete metapackage

- `dde-session` 6.3.1-0ubuntu2: consume the `6.3.1-r1` snapshot and add
  `dde-treeland-display`, exporting `org.deepin.dde.Display1` (monitors,
  primary output, brightness and color temperature) for the quick-settings
  panel under Treeland.
- `dde-tray-loader` 6.3.1-0ubuntu2: consume the `6.3.1-r1` snapshot so the
  eye-comfort-mode tray plugin loads on Wayland as well as X11.
- `dde-control-center` 6.3.1-0ubuntu2: consume the `6.3.1-r1` snapshot with
  the `WIRELESS_CASTING_ENABLED` guard typo fix and build with
  `-DENABLE_WIRELESS_CASTING=ON`, producing the wireless-casting quick-panel
  plugin cleanly instead of reusing stale build output.
- `ubuntudde-desktop` 6.3.9: complete the metapackage with the remaining
  Deepin and GXDE packages (`deepin-voice-note`, `deepin-wallpapers-classic`,
  `com.deepin.gomoku`, `com.deepin.lianliankan`,
  `libdeepin-ocr-plugin-manager`, `gxde-ai-see`, `gxde-ai-controller`,
  `gxde-ai-core`, `gxde-k9`).

### 2026-12-18 — Deepin Voice Notes 6.6.10

- New `deepin-voice-note` 6.6.10-0ubuntu1 package consuming the merged
  `Gentoo-deepinDE/deepin-voice-note` tag `6.6.10` snapshot: Qt 6 / DTK 6
  port with the `libdmr` audio backend (VLC 3 headers and runtime code
  compiled out under `MPV_PLAYENGINE`), Qt 6.10 and Qt 6.12 compatible.
  Installs the editor, manual assets, translations, desktop entry and the
  `org.deepin.voicenote` D-Bus service.
- `treeland` 0.12.5-0ubuntu1 syncs upstream 0.12.5 on the Fedora DDE Remix
  enhanced base with the overlay window-effect, GXDE portal, close-shatter
  and avoidance/slide-planner patches merged in the shared snapshot; the
  Debian patch series is no longer applied at build time.
- `xdg-desktop-portal-dde` 1.1.12-0ubuntu3 updates to Fedora DDE enhanced
  `9deff600` with the upstream 6.3.1 appearance sync, Wayland screenshot and
  PipeWire screencast fixes, native DDE appearance preference and persisted
  global-shortcuts fix.
- `dde-session-shell` 6.3.1-0ubuntu1 syncs upstream 6.3.1 from the merged
  shared snapshot: security-question password reset in the session shell and
  auth-type switching after password expiry, keeping the LightDM Qt 6
  visibility and greeter PAM fallback fixes.
- `dde-wlroots` 0.20.2-0ubuntu4 and `treeland` 0.12.5-0ubuntu2 fix Wayland →
  XWayland drag-and-drop (such as dragging files onto QQ under Treeland) by
  not sending `XdndLeave`/clearing the negotiated action after `XdndDrop`;
  treeland is rebuilt against the updated static wlroots.

### 2026-12-17 — Deepin 27 / DDE 6.3.1 sync

- **Deepin 27 / DDE 6.3.1 sync:** `dde-api`, `dde-appearance`,
  `dde-application-manager`, `dde-control-center`, `dde-daemon`,
  `dde-launchpad`, `dde-network-core`, `dde-services`, `dde-session`,
  `dde-shell`, `dde-tray-loader` and `deepin-service-manager` 6.3.1, plus
  `dde-file-manager` 6.6.16, are packaged from the merged
  `Gentoo-deepinDE` snapshot tags (`6.3.1` / `6.6.16`). All moved packages
  build from the shared snapshots without a Debian patch series;
  `dde-control-center` 6.3.1 adds `dde-security-question-helper` (with
  `libcrypt-dev`); `dde-daemon` 6.3.1 adds accounts security-question
  support and audio event fixes; `dde-shell` 6.3.1 is based on the Fedora
  Remix `fix/crash` branch; `dde-services` 6.3.1 on the Fedora Remix
  duplicate-trigger fix.
- `gxde-ai-see` 1.0.8~beta3-0ubuntu5 (with `gxde-ai-controller`) consumes
  the merged `1.0.8-beta3-dtk6-r2` snapshot and installs the new rounded
  logo for the application, portal entry and Web UI; the portal panel and
  exploded-overview WM blur is disabled on both X11 and Wayland/Treeland
  (the prior X11 portal fixes, larger window grid and Gradle test skip are
  merged in the snapshot).
- The GXDE AI See big-bang portal is provided on both compositors:
  Treeland 0.12.5-0ubuntu1 implements the Wayland/Treeland portal in
  `treeland` (`13-window-effects-and-gxde-portal.patch`, proxied by
  `treeland-sd` as `org.gxde.Portal`), while `deepin-kwin`
  6.1.69-0ubuntu3 implements the X11-session path
  (`08-multitask-portal.patch`).
- `dde-control-center` 6.3.1-0ubuntu1 carries the X11 effect-switch fixes from
  6.3.0-0ubuntu7 (`xcb` platform name instead of `x11`, no sibling-switch
  toggling, immediate KWin `reconfigure`, Stacked avoidance depends on
  Collision push).
- `deepin-kwin` 6.1.69-0ubuntu3 adds
  `07-fallapart-over-scale-close.patch` so the loaded Fall Apart effect owns
  the close animation instead of `kwin4_effect_scale` stealing
  `WindowClosedGrabRole`, and `08-multitask-portal.patch` exposing the X11
  multitask view as `org.gxde.Portal` for AI See: the view stays open during
  the drag, highlights the hovered window, forwards Xdnd enter/position/drop
  with mapped coordinates and the drag icon, and activates the target on
  mouse release.
- New `gxde-k9` 2.0.0-0ubuntu1 supplies the service watchdog required by
  `gxde-ai-see`'s autostart switch; `gxde-ai-see` and `gxde-ai-controller`
  depend on it.
- `dde-tray-loader` 6.3.1-0ubuntu1 and `dde-shell` 6.3.1-0ubuntu1 carry the
  merged tray submenu fixes, media/mail card sizing, remote-session
  switch-user hiding, Wayland display-mode OSD, scoped EGL workaround,
  hover-edge activation and XIO teardown guard.
- `deepin-image-viewer` 6.1.9-0ubuntu1 syncs the latest official release.

### 2026-12-16

- `deepin-kwin` 6.1.61-0ubuntu3, `treeland` 0.12.4-0ubuntu5 and
  `dde-control-center` 6.3.0-0ubuntu5 add window avoidance and slide effects
  for normal windows on the same output. **Tiling-like avoidance** (not
  window tiling: no tiling/maximize state changes and no saved layout) is
  built on *collision push*: collision push pushes overlapping windows
  during interactive move/resize, restoring them when the dragged window
  moves away and keeping them in place on commit; *stacked window avoidance*
  depends on collision push and slides only the windows stacked above a
  raised window aside with a fast critically damped spring and leaves them
  there while the foreground window stays still.
- A separate **Slide Effects** section provides mutually exclusive *slide
  front* (back-to-front) and *slide back* (front-to-back) modes using KWin
  Slide Back geometry (20 px gap, nearest side) with a quick continuous
  out-and-back animation; slide front/back and stacked avoidance keep
  windows inside the work area and avoid other normal windows, and slide
  effects are mutually exclusive with both avoidance switches. Control
  Center groups the avoidance switches under a subpage with a master switch
  (collision push first) and ships translations for every locale. Treeland
  matches the active workspace by workspace ID and
  `15-disable-blur-during-close-shatter.patch` removes the leftover blurred
  backdrop during the close-shatter effect.
- New `gxde-ai-core` 1.0.3~beta2-0ubuntu1 and `gxde-ai-see`
  1.0.8~beta3-0ubuntu1 packages: GXDE AI Core plus the DTK 6 port of GXDE
  AI See from `Gentoo-deepinDE/gxde-ai-see` tag `1.0.8-beta3-dtk6`. The UI is
  ported from GXTK 7 / GxdeBerneseQt6 / dtk2widget to DTK 6
  (`org.deepin.dtk`, `D.DialogWindow`, `D.ApplicationWindow`, `D.TitleBar`,
  `dtk6widget`, `DPlatformHandle`); the Java memory manager is built in
  runtime mode with OpenJDK 21 and no GraalVM download. With thanks to the
  GXDE OS Team, whose GXDE desktop is a community Qt 6 implementation of the
  classic Deepin 15 (DDE 15) experience.
- Official Deepin/DTK sync (all built and installed in the build chroot):
  `dtkcommon`, `dtklog`, `dtkcore`, `dtkgui`, `dtkwidget`,
  `dtkdeclarative`, `dde-qtplatform-plugins`, `deepin-qt6integration`
  6.7.57, `deepin-desktop-base` 2026.12.10, `dde-file-manager` 6.6.15,
  `deepin-camera` 6.5.52, `deepin-system-monitor` 6.5.53,
  `deepin-album` 6.0.72, `deepin-reader` 6.6.7 and
  `deepin-image-viewer` 6.1.8 (`deepin-album` carries
  `01-ffmpeg8-chlayout.patch`; obsolete image-viewer and system-monitor
  patches were dropped).
- `deepin-camera` 6.5.52-0ubuntu1 carries the same five overlay patches for
  CMake 4, FFmpeg 8 removed symbols (without linking libavcodec), C23
  prototypes, `FF_PROFILE_*` aliases and `AVChannelLayout` plus
  `va/va_x11.h`.
- `dde-qtplatform-plugins` 6.7.57-0ubuntu1 uses an augmented orig tarball
  that vendors the Qt 6.10.2 xcb private headers under
  `xcb/libqt6xcbqpa-dev/6.10.2`; see `debian/README.source` in that package.
- `dde-control-center` 6.3.0-0ubuntu4 adds `10-window-effect-switches.patch`:
  Treeland effect switches for drag translucency, Wobbly Windows and close
  shatter, X11 `fallapart` load/unload, QML switch page and
  zh_CN/zh_TW/zh_HK translations.
- `treeland` 0.12.4-0ubuntu4 carries the updated
  `13-window-effects-and-gxde-portal.patch`: drag translucency, Wobbly
  Windows, close shatter and the GXDE AI See portal (`org.gxde.Portal`)
  proxied through `treeland-sd` on the session bus, with native drop
  redirection and Qt Quick hover-leave suppression so drops reach the
  hovered window.

### 2026-12-15

- `treeland` 0.12.4-0ubuntu3 syncs Ubuntu to the treeland-enhanced 0.12.4
  snapshot from the Gentoo overlay and carries the blur-region rectangle
  cap fix (512 instead of 64, so the three rounded dock islands no longer
  fall back to a bounding-box blur across the gaps), plus
  `11-round-xwayland-undecorated-windows.patch` so managed frameless or
  client-decorated X11 windows (such as QQ) get the compositor corner radius
  even without a server-side decoration item, and
  `12-round-undecorated-wayland-toplevels.patch` so undecorated Wayland
  toplevels without client-side shadow margins (such as Clash Verge with
  decorations disabled) are rounded as well. Rebuilt against the patched
  `dde-wlroots` below so the bundled wlroots accepts compressed Intel Xe
  DMA-BUFs.
- `dde-wlroots` 0.20.2-0ubuntu3 syncs to the 0.20.2-9bb37ab snapshot (needed
  by treeland 0.12.4 for `wlr_output_cursor_in_fence_supported`) with the
  Wayland floor relaxed for Ubuntu 26.04's wayland 1.24 / wayland-protocols
  1.47 and `02-dmabuf-allow-compressed-size.patch`. The wlroots
  `lseek` stride * height check now only applies to linear or implicit
  DMA-BUFs; with Intel Xe compressed modifiers on small buffers the GEM
  allocation is smaller than stride * height, and rejecting the valid
  Xwayland buffer produced a Wayland protocol error that exited Xwayland and
  killed X11 clients such as QQ.
- `dtkdeclarative` 6.7.56-0ubuntu5 carries the complete Gentoo overlay patch
  set: per-region blur activation (`01-behind-window-blur-activate`),
  Qt 6.12 palette/vulkan-header fixes and the null scene-graph guard.
- `dde-default-settings` 1.0.2 installs its DConfig overrides under
  `/usr/share/dsg/configs/overrides/` where dde-dconfig actually reads them,
  restoring the Macaron theme, dock and XSettings defaults.
- `dde-api` 6.3.0-0ubuntu4 installs the `LocaleHelper1` D-Bus systemd alias,
  `deepin-api-tmpfiles.conf`, and moves the device polkit rule to
  `/usr/share/polkit-1/rules.d`.
- `deepin-compressor` 6.5.43-0ubuntu2 adds
  `/etc/ld.so.conf.d/deepin-compressor.conf` for its plugin directory;
  `deepin-kwin` 6.1.61-0ubuntu2 depends on `kglobalacceld` so
  `dde-fakewm.service` can activate `plasma-kglobalaccel.service`;
  `dtkdeclarative` 6.7.56-0ubuntu3 carries the null scene-graph context blur
  guard.
- `deepin-desktop` 6.3.1 adds `dde-calendar`,
  `dde-wirelesscasting-plugin`, `deepin-theme-macaron` and
  `deepin-xdgicon-convert`; `ubuntudde-desktop` 6.3.8 also pulls in the four
  optional live wallpapers, `treeland-wayland-session`, `deepin-anything` and
  `deepin-fcitx5configtool-plugin`.
- New `deepin-anything` 7.1.3 (DKMS `vfs_monitor` module plus server and
  D-Bus index services, built against the Ubuntu 7.0 kernel headers) and
  `deepin-fcitx5configtool-plugin` 6.1.0.
- `dde-daemon` 6.3.0-0ubuntu5 installs the polkit action files missing from
  the Ubuntu source snapshot: `backlight-helper`, `display`, `airplane`,
  `bluetooth`, `gesture`, `greeter`, `imageeffect`, `lockservice`,
  `swapschedhelper`, `timedate` and `uadp`. Without the backlight policy
  polkitd returned "Action org.deepin.dde.backlight-helper.doAction is not
  registered" and the brightness slider had no effect.
- `deepin-pw-check` 6.1.0-0ubuntu3 installs its polkit policy and depends on
  `polkitd` instead of the removed `policykit-1` package name.
- `dde-file-manager` 6.6.13-0ubuntu7 syncs the remaining desktop-plugin fixes
  from the Gentoo overlay, including `04-wait-valid-screens.patch` so
  ddplugin-core waits for valid screens before building the desktop frame
  (fixes missing desktop context menu and wallpaper updates), plus the
  centralized DPF event converter, executable trash script and
  property-dialog helper fixes.
- `dde-wallpaper` 1.0.0-0ubuntu2 no longer enables the static wallpaper helper
  and masks it; the dde-shell desktop plugin owns the desktop background and
  input, so the helper no longer swallows right-clicks.
- `deepin-image-viewer` 6.1.7-0ubuntu2 restores the null-device guard in the
  libraw QImageIOPlugin (`02-raw-plugin-null-device.patch` from the Gentoo
  overlay). Without it `QImageReader::supportedImageFormats()` segfaults
  inside `QImageIOPlugin::capabilities()`, which took down
  `dde-file-manager`'s clipboard handler and crash-looped `dde-shell`,
  leaving the dock and launcher missing.
- `dde-launchpad` 6.3.0-0ubuntu3 depends on `libappstreamqt3`, fixing the
  launcher applet failing to load its shared library.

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
