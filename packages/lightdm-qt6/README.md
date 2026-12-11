# lightdm-qt6

Ubuntu packaging for the LightDM Qt 6 client library, used by the
`ubuntu-deepinde` PPA on Ubuntu 26.04 (resolute).

- Upstream: https://github.com/ubuntu/lightdm
- Version: 1.33.0
- PPA: `ppa:up-inhalchu/ubuntu-deepinde`

Ubuntu 26.04 ships LightDM Qt 5 bindings only.  DDE 6.3's greeter and lock
screen require `liblightdm-qt6-3`, so this package builds just the Qt 6
client library and development files from LightDM 1.33.  It does not
replace or reconfigure the Ubuntu LightDM daemon.
