#!/usr/bin/env bash
set -euo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$REPO/.cache" "$REPO/outputs" "$REPO/demo" "$REPO/scripts"

if [ ! -x "$REPO/toolchain/rattle-x86_64-linux/bin/rattle" ]; then
  echo "error: Rattle toolchain is missing. Run scripts/setup-toolchain.sh first." >&2
  exit 1
fi

podman pull docker.io/library/rust:1-bookworm

if [ -t 0 ]; then
  tty_flags=(-it)
else
  tty_flags=(-i)
fi

if [ "${1:-}" = "-lc" ]; then
  shift
  cmd=(bash -c "$*")
elif [ "$#" -eq 0 ]; then
  cmd=(bash)
else
  cmd=(bash -c "$*")
fi

podman run --rm "${tty_flags[@]}" \
  -v "$REPO/toolchain/rattle-x86_64-linux:/opt/rattle:ro,Z" \
  -v "$REPO/demo:/work:Z" \
  -v "$REPO/outputs:/outputs:Z" \
  -v "$REPO/scripts:/scripts:ro,Z" \
  -v "$REPO/.cache:/cache:Z" \
  -e PATH="/opt/rattle/bin:/usr/local/cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  -e XDG_CACHE_HOME=/cache \
  -w /work \
  docker.io/library/rust:1-bookworm \
  "${cmd[@]}"
