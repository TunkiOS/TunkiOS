#!/usr/bin/env python3
"""Prepare pinned Swift package sources for the network-isolated image build."""

import json
import pathlib
import re
import subprocess
import sys


def run(*arguments):
    subprocess.run(arguments, check=True)


def archive_revision(url, revision, repository, destination):
    if not repository.exists():
        run("git", "init", "--bare", str(repository))
    run("git", "-C", str(repository), "fetch", "--depth=1", "--no-tags", url, revision)
    actual = subprocess.check_output(
        ["git", "-C", str(repository), "rev-parse", "FETCH_HEAD"], text=True
    ).strip()
    if actual != revision:
        raise RuntimeError(f"Expected {revision}, fetched {actual}")
    destination.mkdir(parents=True)
    archive = subprocess.Popen(
        ["git", "-C", str(repository), "archive", revision], stdout=subprocess.PIPE
    )
    with archive.stdout:
        subprocess.run(
            ["tar", "-x", "-C", str(destination), "-f", "-"], stdin=archive.stdout, check=True
        )
    if archive.wait() != 0:
        raise RuntimeError(f"Could not archive {revision}")


def main():
    resolved, cache, vendor = map(pathlib.Path, sys.argv[1:])
    cache.mkdir(parents=True, exist_ok=True)
    vendor.mkdir(parents=True, exist_ok=True)
    package = json.loads(resolved.read_text())
    for pin in package["pins"]:
        identity = pin["identity"]
        revision = pin["state"]["revision"]
        if not re.fullmatch(r"[a-z0-9-]+", identity) or not re.fullmatch(r"[0-9a-f]{40}", revision):
            raise ValueError("Invalid locked dependency identity or revision")
        name = "Bluetooth" if identity == "bluetooth" else identity
        archive_revision(
            pin["location"], revision, cache / identity, vendor / name
        )


if __name__ == "__main__":
    main()
