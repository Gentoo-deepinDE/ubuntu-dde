# ubuntu-dde / DDE task checkpoint

Saved: 2026-12-11 18:10 +0800, before reboot.

## Repositories

- Ubuntu packaging: `/home/halcyon_rain/ubuntu-dde` (persistent copy)
  - HEAD `b1e7804` "packaging: fix Debian build deps and local build issues for core packages"
  - GitHub remote `Gentoo-deepinDE/ubuntu-dde` was at `30fff0d` when last pushed.
    Push retry needed.
- Git bundle: `/home/halcyon_rain/ubuntu-dde.bundle` (all refs)
- Gentoo overlay: `/home/halcyon_rain/dde-overlay`
  - HEAD `bf7755c` (dde-dock removed, merged into dde-shell), pushed.
- Shared source repos: `Gentoo-deepinDE/<package>`.

## Build environment

The Ubuntu chroot lives on `/dev/nvme0n1p2`; after reboot it may NOT be mounted:

```sh
mount /dev/nvme0n1p2 /mnt/ubuntu
```

- Work dir: `/mnt/ubuntu/home/halcyon_rain/ppa-work`
- Local APT repo: `ppa-work/local-repo/repo`
  - chroot source: `/etc/apt/sources.list.d/local-deepin.list`
- Built debs: `ppa-work/debs-publish` and `ppa-work/*.deb`
- Huge number of source trees and build logs are in `ppa-work/`.

## Progress

- Total source packages: **81**
- Built locally: **32**
- Remaining: **49**
- Core remaining: `dde-file-manager`, `dde-services`, `dde-seatd`,
  `dde-default-settings`, `dde-calendar`, `dde-clipboard`,
  `dde-shell-weather-plugin`, `dde-wlroots`, `ddm`, `treeland`,
  `xdg-desktop-portal-dde`, `deepin-desktop`, `deepin-desktop-base`
  (built, deb may exist), `deepin-desktop-config`, `deepin-desktop-full`,
  themes/wallpapers.

Built list (32): dde-account-faces, dde-api, dde-app-services,
dde-appearance, dde-application-manager, dde-control-center, dde-daemon,
dde-launchpad, dde-network-core, dde-polkit-agent, dde-qt-dbus-factory,
dde-qt6integration, dde-qtplatform-plugins, dde-session, dde-session-shell,
dde-shell, dde-session-ui, dde-tray-loader, deepin-desktop-schemas,
deepin-pdfium, deepin-pw-check, deepin-service-manager, dtkcommon, dtkcore,
dtkdeclarative, dtkgui, dtklog, dtkwidget, lightdm-qt6, startdde,
treeland-protocols, util-dfm, wlr-protocols.

## Pending build fixes

- `dde-file-manager`: many deps; recursive dependency crawl was stopped.
  Need `libdmr-dev` (deepin-movie), `libdeepin-service-framework-dev`,
  `libdfm6-*` (all built), `libheif-dev`, `taglib`, KF6 runtime libs.
  Continue by extracting built local debs + direct build.
- `dde-services`: missing `libxss-dev`; added to Build-Depends, not yet
  successfully packaged.
- `dde-seatd`: needs `meson` (downloaded/extracted) and scdoc; retry.
- `dde-default-settings`: synthetic package; install step fails because
  `data/overrides` creates `usr/share/dsg/configs/` before parent exists.
  Fix rules to `install -d` the target first.
- `dde-session-shell`, `dde-shell`, `dde-control-center`, `dde-launchpad`,
  `dde-network-core`, `util-dfm`, `deepin-pdfium`, `dde-qt-dbus-factory`,
  `dde-session-ui` have built successfully.
- `dde-network-core`, `util-dfm` etc. use `--ignore-missing-info` for
  private Qt/KF libs and explicit runtime deps.

## X11 recovery state

The host X11 session broke with Xorg segfaulting during driver probe
(Intel Arrow Lake + NVIDIA RTX 5060). Actions taken:

- `/etc/X11/Xsession.d/00deepin-dde-env`: `QT_QPA_PLATFORM` changed from
  `dxcb;xcb` to `xcb` temporarily.
- `/etc/X11/xorg.conf.d/10-intel-modesetting.conf` added forcing Intel
  `modesetting` (did not fully fix Xorg; Xorg picked card1/no screen).
- `lightdm` stopped and disabled.
- `ddm` enabled as `display-manager.service` and active; treeland +
  Xwayland were running. This is the current boot target.

If DDM still shows no greeter after reboot, from a TTY:

```sh
systemctl start ddm
# or:
systemctl start lightdm
# undo temporary config if needed:
rm /etc/X11/xorg.conf.d/10-intel-modesetting.conf
```

## GitHub shared repos status

Requirement: shared repos must be distribution-neutral source trees.
`debian/` must stay only in `ubuntu-dde`.

- New 11 repos (`dtkcommon`, `dtklog`, `dtkcore`, `dtkgui`,
  `dtkdeclarative`, `dtkwidget`, `dde-app-services`, `dde-qt6integration`,
  `dde-qtplatform-plugins`, `dde-account-faces`, `treeland-protocols`):
  About descriptions changed to neutral; `debian/` removed for dtkcommon,
  dtklog, dtkgui (cleaned) and pending for the rest.
- Existing repos: `deepin-pw-check`, `dde-tray-loader`,
  `deepin-desktop-schemas` cleaned; `dde-api`, `dde-daemon`,
  `dde-file-manager`, `dde-wlroots`, `ddm`, `treeland` still contain
  `debian/` due network failures. Retry with git clone/push when network
  is stable.
- Do NOT force-overwrite user-authored READMEs. Only remove `debian/`.

## Next steps

1. Remount `/mnt/ubuntu`, verify `ddm`/graphical login.
2. Finish `dde-default-settings`, `dde-services`, `dde-seatd`.
3. Build `dde-file-manager` after installing `libdmr-dev` etc.
4. Build remaining core: `dde-calendar`, `dde-clipboard`,
   `dde-shell-weather-plugin`, `dde-wlroots`, `ddm`, `treeland`,
   `xdg-desktop-portal-dde`, `deepin-desktop`, `deepin-desktop-config`,
   `deepin-desktop-full`, themes/wallpapers.
5. Publish all built debs + regenerated signed flat APT index to
   `ubuntu-dde` release `repo`.
6. Commit/push `ubuntu-dde` HEAD `b1e7804` (network permitting).
7. Finish shared-repo `debian/` cleanup.
