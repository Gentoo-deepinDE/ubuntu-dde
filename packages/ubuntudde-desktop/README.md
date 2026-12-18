# ubuntudde-desktop

User-facing metapackage for the `ubuntu-deepinde` APT repository, named after
`ubuntu-desktop` and `kubuntu-desktop`.  It builds on `deepin-desktop` and
adds the lock screen, power helper, Treeland session and the Deepin
applications available in this repository or Ubuntu archive, plus the
GXDE AI See / GXDE AI Core / GXDE K9 packages and the Deepin games, voice
notes and OCR plugin manager.

The old `deepin-desktop-full` package is gone; `ubuntudde-desktop` declares
`Conflicts`/`Replaces` so upgrades remove it automatically.
