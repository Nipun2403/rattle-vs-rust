# rattle-vs-rust

Same `clamp` bug in three panes: plain Rust, the Rattle Rust dialect, and the Rattle Rust dialect with AnTT contracts.

Compile and prove run in a Podman container. The host needs `podman`, `curl`, and `sha256sum`.

## Clone and set up

```bash
git clone git@github.com:Nipun2403/rattle-vs-rust.git
cd rattle-vs-rust
chmod +x scripts/setup-toolchain.sh scripts/enter-container.sh scripts/capture-results.sh
./scripts/setup-toolchain.sh | tee outputs/setup-hashes.txt
```

`outputs/setup-hashes.txt` must show both hashes and `OK`:

```
fd8940895869c128ae6f43b01366ef292168f139a247633582601b729179fcca  rattle-x86_64-linux.tar.gz
rattle-x86_64-linux.tar.gz: OK
f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0  rattle-x86_64-linux/bin/rattle
rattle-x86_64-linux/bin/rattle: OK
```

The toolchain stays in `downloads/`, `toolchain/`, and `.cache/`. Git ignores those folders.

## Smoke test

```bash
./scripts/enter-container.sh -lc 'rustc --version && rattle-run --help && rattle-run --proved /opt/rattle/examples/width; echo exit:$?'
```

The width program exits with status `6`.

The container starts in `/work`, which is `demo/`. Pane 1 source is `/work/pane1_rust/`. Keep compile and run in one quoted command.

## Pane 1: plain Rust

```bash
./scripts/enter-container.sh -lc 'cd /work/pane1_rust && rustc --edition 2021 clamp.rs -o clamp && ./clamp'
./scripts/enter-container.sh -lc 'cd /work/pane1_rust && rustc --edition 2021 --test tests.rs -o clamp_tests && ./clamp_tests'
./scripts/enter-container.sh -lc 'cd /work/pane1_rust && ./clamp_tests --include-ignored'
./scripts/enter-container.sh -lc 'cd /work/pane1_rust && clippy-driver --edition 2021 clamp.rs'
```

The demo run prints `clamp(500, 1, 100) = 1` and `page_size(500) = 1`. Ordinary tests pass. The ignored tests fail with `left: 1` and `right: 100`.

Or capture the Pane 1 logs:

```bash
./scripts/enter-container.sh -lc '/scripts/capture-results.sh pane1'
```

## Pane 2: Rattle Rust dialect

```bash
./scripts/enter-container.sh -lc 'rattle-run --proved pane2_dialect'
```

The proved build succeeds. The large inputs still print `1`.

## Pane 3: dialect plus contracts

`main` on this branch has the fixed high branch `y = hi`. To show the contract refusal, set the high branch in `demo/pane3_contracts/src/main.rt` to `y = lo`, then run:

```bash
./scripts/enter-container.sh -lc 'rattle-run --proved pane3_contracts'
```

The proved build fails on `clamp` `ensures`. Exit code `1`. The program does not run.

Then set the high branch back to `y = hi` and run the same command. The proved build succeeds. Exit code `0`. The large inputs print `100`.

`--proved` is required. Do not add `--unproved` or `--axiom`.

## Capture all logs

`scripts/capture-results.sh all` needs the buggy Pane 3 source (`y = lo` in the high branch). After the fix, capture Pane 3 with:

```bash
./scripts/enter-container.sh -lc '/scripts/capture-results.sh pane3-fixed'
```
