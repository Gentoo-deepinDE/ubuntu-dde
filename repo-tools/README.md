# ubuntu-dde

Signed flat APT repository for the **ubuntu-deepinde** packages (Ubuntu 26.04
`resolute`). Packages are built locally, uploaded as GitHub Release assets,
and indexed here.

## Add the repository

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

The source uses the GitHub Release `repo` tag. Every publish replaces the
assets in that release, so the URL stays stable.

## Publish packages

```sh
# Put all built .deb files in one directory, then:
GPG_KEY=826EAE7AE08107D78BB3BCF83C8ECB0500F2DCC5 \
  scripts/publish.sh /path/to/debs
```

`scripts/make-index.py` writes `Packages`, `Packages.gz`, `Release`,
`InRelease`, `Release.gpg` and exports the public key. `scripts/publish.sh`
uploads them to the rolling `repo` release with `gh release upload --clobber`.

## Layout

- `scripts/make-index.py` – generate and sign the repository index
- `scripts/publish.sh` – publish a directory of `.deb` files
- `repo/` – generated output (not committed)

## Notes

- The repository is flat; the apt suite is `./`.
- Signing key fingerprint:
  `11E38F41438658CA4937BA2D9E946C31AAF00906`
- Package sources live in
  [Gentoo-deepinDE/ubuntu-dde](https://github.com/Gentoo-deepinDE/ubuntu-dde).
