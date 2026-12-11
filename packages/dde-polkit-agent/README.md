# dde-polkit-agent

Ubuntu packaging for the DDE PolicyKit agent, used by the `ubuntu-deepinde`
GitHub APT repository on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/linuxdeepin/dde-polkit-agent
- Version: 6.0.25
- APT: https://github.com/Gentoo-deepinDE/ubuntu-dde/releases/tag/repo

The overlay patch removes the `dde-shell` layer-shell dependency for the
X11 session; the agent still runs as a normal PolicyKit dialog.
