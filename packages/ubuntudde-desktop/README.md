# ubuntudde-desktop

User-facing metapackage for the `ubuntu-deepinde` APT repository, named after
`ubuntu-desktop` and `kubuntu-desktop`.  It builds on `deepin-desktop` and
adds the lock screen, power helper, Treeland session and the Deepin
applications available in this repository or Ubuntu archive.

The old `deepin-desktop-full` package is gone; `ubuntudde-desktop` declares
`Conflicts`/`Replaces` so upgrades remove it automatically.
