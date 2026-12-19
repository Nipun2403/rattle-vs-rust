#!/usr/bin/env bash
set -euo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
ARCHIVE=rattle-x86_64-linux.tar.gz
URL=https://github.com/mikamika06/rattleup/releases/download/rattle-3237c1496
ARCHIVE_HASH=fd8940895869c128ae6f43b01366ef292168f139a247633582601b729179fcca
BIN_HASH=f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0
BIN_REL=rattle-x86_64-linux/bin/rattle

mkdir -p "$REPO/downloads" "$REPO/toolchain" "$REPO/.cache"
cd "$REPO/downloads"
curl -fLO "$URL/$ARCHIVE"
curl -fLO "$URL/$ARCHIVE.sha256"
echo "$ARCHIVE_HASH  $ARCHIVE"
echo "$ARCHIVE_HASH  $ARCHIVE" | sha256sum -c -
tar -xzf "$ARCHIVE" -C "$REPO/toolchain"
cd "$REPO/toolchain"
echo "$BIN_HASH  $BIN_REL"
echo "$BIN_HASH  $BIN_REL" | sha256sum -c -
