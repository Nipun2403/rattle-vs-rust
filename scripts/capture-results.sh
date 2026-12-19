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

demo3_source() {
  local candidate
  for candidate in \
    /work/demo3_contracts/src/main.rt \
    "$(cd "$(dirname "$0")/.." && pwd)/demo/demo3_contracts/src/main.rt"
  do
    if [ -f "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

require_buggy_demo3_source() {
  local src
  if ! src=$(demo3_source); then
    echo "error: cannot find demo/demo3_contracts/src/main.rt. The buggy log must not be overwritten from the fixed tree." >&2
    exit 1
  fi
  # The high branch must still assign y = lo. The low branch also assigns y = lo.
  if ! grep -A2 'if y > hi' "$src" | grep -q 'y = lo'; then
    echo "error: demo3-buggy refuses to run because demo/demo3_contracts/src/main.rt no longer has the high-branch assignment y = lo. The buggy log must not be overwritten from the fixed tree." >&2
    exit 1
  fi
}

case ${1:-all} in
  demo1)
    cd /work/demo1_rust
    demo1_status=0
    log demo1-run.txt bash -c 'rustc --edition 2021 clamp.rs -o clamp && ./clamp' || demo1_status=$?
    log demo1-tests.txt bash -c 'rustc --edition 2021 --test tests.rs -o clamp_tests && ./clamp_tests' || demo1_status=$?
    # Ignored tests are expected to fail; still continue to Clippy.
    log demo1-tests-ignored.txt bash -c './clamp_tests --include-ignored' || true
    need_clippy
    log demo1-clippy.txt clippy-driver --edition 2021 clamp.rs || demo1_status=$?
    exit "$demo1_status"
    ;;
  demo2)
    cd /work
    log demo2-proved.txt bash -c 'rattle-run --proved demo2_dialect'
    ;;
  demo3-buggy)
    require_buggy_demo3_source
    cd /work
    log demo3-buggy.txt bash -c 'rattle-run --proved demo3_contracts'
    ;;
  demo3-fixed)
    cd /work
    log demo3-fixed.txt bash -c 'rattle-run --proved demo3_contracts'
    ;;
  all)
    require_buggy_demo3_source
    "$0" demo1
    "$0" demo2
    # Demo 3 buggy is expected to fail. If it proves, the contract is too weak.
    if "$0" demo3-buggy; then
      echo "error: demo3-buggy proved; the contract is too weak" >&2
      exit 1
    fi
    "$0" demo3-fixed
    ;;
  *)
    echo "usage: capture-results.sh [demo1|demo2|demo3-buggy|demo3-fixed|all]" >&2
    exit 2
    ;;
esac
