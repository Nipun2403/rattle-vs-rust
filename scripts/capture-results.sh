#!/usr/bin/env bash
set -euo pipefail

log() {
  local file=$1
  shift
  local code=0
  {
    echo "command: $*"
    set +e
    "$@"
    code=$?
    set -e
    echo "exit: $code"
  } >"/outputs/$file" 2>&1
  return "$code"
}

need_clippy() {
  # rustup ships a clippy-driver stub even when the component is missing.
  if ! clippy-driver --version >/dev/null 2>&1; then
    rustup component add clippy
  fi
}

pane3_source() {
  local candidate
  for candidate in \
    /work/pane3_contracts/src/main.rt \
    "$(cd "$(dirname "$0")/.." && pwd)/demo/pane3_contracts/src/main.rt"
  do
    if [ -f "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

require_buggy_pane3_source() {
  local src
  if ! src=$(pane3_source); then
    echo "error: cannot find demo/pane3_contracts/src/main.rt. The buggy log must not be overwritten from the fixed tree." >&2
    exit 1
  fi
  # The high branch must still assign y = lo. The low branch also assigns y = lo.
  if ! grep -A2 'if y > hi' "$src" | grep -q 'y = lo'; then
    echo "error: pane3-buggy refuses to run because demo/pane3_contracts/src/main.rt no longer has the high-branch assignment y = lo. The buggy log must not be overwritten from the fixed tree." >&2
    exit 1
  fi
}

case ${1:-all} in
  pane1)
    cd /work/pane1_rust
    pane1_status=0
    log pane1-run.txt bash -c 'rustc --edition 2021 clamp.rs -o clamp && ./clamp' || pane1_status=$?
    log pane1-tests.txt bash -c 'rustc --edition 2021 --test tests.rs -o clamp_tests && ./clamp_tests' || pane1_status=$?
    # Ignored tests are expected to fail; still continue to Clippy.
    log pane1-tests-ignored.txt bash -c './clamp_tests --include-ignored' || true
    need_clippy
    log pane1-clippy.txt clippy-driver --edition 2021 clamp.rs || pane1_status=$?
    exit "$pane1_status"
    ;;
  pane2)
    cd /work
    log pane2-proved.txt bash -c 'rattle-run --proved pane2_dialect'
    ;;
  pane3-buggy)
    require_buggy_pane3_source
    cd /work
    log pane3-buggy.txt bash -c 'rattle-run --proved pane3_contracts'
    ;;
  pane3-fixed)
    cd /work
    log pane3-fixed.txt bash -c 'rattle-run --proved pane3_contracts'
    ;;
  all)
    require_buggy_pane3_source
    "$0" pane1
    "$0" pane2
    # Pane 3 buggy is expected to fail. If it proves, the contract is too weak.
    if "$0" pane3-buggy; then
      echo "error: pane3-buggy proved; the contract is too weak" >&2
      exit 1
    fi
    "$0" pane3-fixed
    ;;
  *)
    echo "usage: capture-results.sh [pane1|pane2|pane3-buggy|pane3-fixed|all]" >&2
    exit 2
    ;;
esac
