#!/usr/bin/env python3
"""Build a flat, signed APT repository from a directory of .deb files.

Usage: make-index.py DEB_DIR REPO_DIR [--key FINGERPRINT]

The generated repository is meant to be uploaded as GitHub Release assets.
The apt source line is:

  deb [signed-by=/usr/share/keyrings/ubuntu-deepinde.gpg] \
      https://github.com/Gentoo-deepinDE/ubuntu-deepinde-repo/releases/download/repo ./

"""

import gzip
import hashlib
import os
import shutil
import subprocess
import sys
from datetime import datetime, timezone

FIELDS_TO_DROP = {
    "filename", "size", "md5sum", "sha1", "sha256", "description-md5",
}


def run(cmd):
    return subprocess.check_output(cmd, text=True)


def deb_control(path):
    out = run(["dpkg-deb", "-f", path])
    fields = []
    for line in out.splitlines():
        if line.startswith(" ") or line.startswith("\t") or not line:
            if fields:
                fields[-1] += "\n" + line
            continue
        fields.append(line)
    return fields


def sha(path, algo):
    h = hashlib.new(algo)
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    if len(sys.argv) < 3:
        sys.exit("usage: make-index.py DEB_DIR REPO_DIR [--key FPR]")
    deb_dir = os.path.abspath(sys.argv[1])
    repo_dir = os.path.abspath(sys.argv[2])
    key = None
    if "--key" in sys.argv:
        key = sys.argv[sys.argv.index("--key") + 1]
    suite = "resolute"
    if "--suite" in sys.argv:
        suite = sys.argv[sys.argv.index("--suite") + 1]
    architectures = "amd64 arm64"
    if "--architectures" in sys.argv:
        architectures = sys.argv[sys.argv.index("--architectures") + 1]
    repo_version = ""
    if "--version" in sys.argv:
        repo_version = sys.argv[sys.argv.index("--version") + 1]
    elif os.path.exists(os.path.join(os.path.dirname(__file__), "VERSION")):
        repo_version = open(os.path.join(os.path.dirname(__file__), "VERSION")).read().strip()

    os.makedirs(repo_dir, exist_ok=True)
    debs = sorted(
        os.path.join(deb_dir, n) for n in os.listdir(deb_dir)
        if n.endswith(".deb")
    )
    if not debs:
        sys.exit("no .deb files found")

    packages = []
    for deb in debs:
        name = os.path.basename(deb)
        shutil.copy2(deb, os.path.join(repo_dir, name))
        fields = [
            f for f in deb_control(deb)
            if f.split(":", 1)[0].lower() not in FIELDS_TO_DROP
        ]
        fields += [
            f"Filename: ./{name}",
            f"Size: {os.path.getsize(deb)}",
            f"MD5sum: {sha(deb, 'md5')}",
            f"SHA1: {sha(deb, 'sha1')}",
            f"SHA256: {sha(deb, 'sha256')}",
        ]
        packages.append("\n".join(fields))

    packages.sort(key=lambda p: (
        next(l.split(": ", 1)[1] for l in p.splitlines() if l.startswith("Package: ")),
        next(l.split(": ", 1)[1] for l in p.splitlines() if l.startswith("Version: ")),
    ))
    packages_text = "\n\n".join(packages) + "\n"
    with open(os.path.join(repo_dir, "Packages"), "w") as f:
        f.write(packages_text)
    with open(os.path.join(repo_dir, "Packages.gz"), "wb") as f:
        with gzip.GzipFile(fileobj=f, mode="wb", mtime=0) as gz:
            gz.write(packages_text.encode())

    index_files = ["Packages", "Packages.gz"]
    lines = [
        "Origin: Ubuntu Deepin",
        f"Label: Ubuntu Deepin {repo_version}".rstrip(),
        f"Suite: {suite}",
        f"Codename: {suite}",
        "Date: " + datetime.now(timezone.utc).strftime("%a, %d %b %Y %H:%M:%S UTC"),
        f"Architectures: {architectures}",
        "Components: main",
        f"Description: Ubuntu Deepin packages for {suite}",
    ]
    for algo, field in (("md5", "MD5Sum"), ("sha1", "SHA1"), ("sha256", "SHA256")):
        lines.append(f"{field}:")
        for name in index_files:
            path = os.path.join(repo_dir, name)
            lines.append(f" {sha(path, algo)} {os.path.getsize(path)} {name}")
    release = "\n".join(lines) + "\n"
    with open(os.path.join(repo_dir, "Release"), "w") as f:
        f.write(release)

    if key:
        env = dict(os.environ)
        subprocess.run(
            ["gpg", "--batch", "--yes", "--pinentry-mode", "loopback", "--passphrase", "", "--default-key", key,
             "--clearsign", "-o", os.path.join(repo_dir, "InRelease"),
             os.path.join(repo_dir, "Release")],
            check=True, env=env,
        )
        subprocess.run(
            ["gpg", "--batch", "--yes", "--pinentry-mode", "loopback", "--passphrase", "", "--default-key", key,
             "-abs", "-o", os.path.join(repo_dir, "Release.gpg"),
             os.path.join(repo_dir, "Release")],
            check=True, env=env,
        )
        for out, armor in (("ubuntu-deepinde.asc", True), ("ubuntu-deepinde.gpg", False)):
            cmd = ["gpg", "--export"]
            if armor:
                cmd.append("--armor")
            cmd += [key]
            with open(os.path.join(repo_dir, out), "wb") as f:
                subprocess.run(cmd, check=True, stdout=f, env=env)

    print(f"repository written to {repo_dir}: {len(debs)} packages")


if __name__ == "__main__":
    main()
