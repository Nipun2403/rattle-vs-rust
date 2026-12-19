# Rattle vs Rust Comparison

This repository shows the same `clamp` bug in three demos.

- Demo 1 uses plain Rust.
- In Demo 1, read an ignored test as a missing test. A missing test is a test that a production suite did not have.
- Demo 2 uses the Rattle Rust dialect.
- Demo 3 uses the Rattle Rust dialect with AnTT contracts.

Compile and prove run in a Podman container. The host needs `podman`, `curl`, and `sha256sum`.

## TLDR

This repository uses one small `clamp` bug as an example to show what might happen when a bug is easy to miss and a missing test can let that bug reach production.

Demo 1 shows plain Rust. `rustc`, the ordinary tests, and Clippy accept the buggy file due to missing test cases. Demo 2 shows the Rattle Rust dialect. The proved build accepts the same buggy body. The program is safe. The program still returns the wrong value. 

Demo 3 adds a contract and a spec. The proved build refuses the buggy body. The refusal does not need a test that names `500`. After the one-line fix, the same contract proves. The program then prints the correct value `100`.

The conclusion: write a correct spec. Let the language check that the code follows that spec. A test suite can miss an edge case. A coding agent can also accept its own wrong work. A proved contract checks the body against the spec.

## Summary

The goal of this repository is to show one production risk with a small example. An edge-case bug can pass the usual checks. In a large system, that bug can then break a service, a port, or another moving part.

If a programmer or a coding agent misses a test, the ordinary suite can stay green. The Demo 1 ignored tests stand for those missing tests. The ordinary run reports `4 passed` and `2 ignored`. The missing tests fail with `left: 1` and `right: 100`.

A second risk is self-check. If the same agent writes the code and then reviews that code, the agent can accept the work. The work can still be wrong. A separate checker is then useful.

Rattle changes the check. The programmer writes the intended result as a spec. The function gets a contract. The proved build accepts the program only when the body meets that contract. On this demo, that check is stronger than a test that someone forgot to write.

The hard work moves. The team must define the correct result. The team does not need to invent every edge input first. Testing still has a place. The main duty is a precise spec.

Rattle is an experimental research preview. This repository shows the principle on one function. It does not show production use, benchmarks, or a full enterprise rollout.

## What this proves

On this example, the logs show these facts:

- `rustc` accepts the buggy Demo 1 file.
- The ordinary Demo 1 tests pass. The missing tests fail.
- Clippy prints no warning on the buggy Demo 1 file when a few test cases were forgotten.
- The Demo 2 proved build succeeds. Both large inputs still print `1`.
- The Demo 3 proved build refuses the buggy body. The open goal is `result ≡ specs.clamp x lo hi`.
- After the high branch changes from `y = lo` to `y = hi`, the same Demo 3 contract proves. Both large inputs print `100`.

A dialect verdict means the program is safe. Demo 2 shows that a safe program can still return the wrong answer.

## What this does not prove

This repository does not prove these claims:

- A weak contract is enough. If `ensures` only said that the result is a `u32`, the buggy body could still prove.
- A wrong spec is safe. The prover checks the body against the spec. The prover does not invent the intended `clamp`.
- Every caller is safe. `requires { lo ≤ hi }` limits the claim. A caller that breaks `requires` is outside this contract.
- Tests still help. This demo shows that a missing test can hide the bug.
- An agent cannot write a weak spec. The contract is only as strong as the spec.
- Rattle is ready for production. Rattle is an experimental research preview. This demo does not give benchmarks or enterprise results.

## Results

These results come from the logs in `outputs/`.

| Demo                                                   | Command                                                                | Exit code | Result                                                |
| ------------------------------------------------------ | ---------------------------------------------------------------------- | --------- | ----------------------------------------------------- |
| Demo 1 run                                             | `rustc --edition 2021 clamp.rs -o clamp && ./clamp`                    | `0`       | `clamp(500, 1, 100) = 1` and `page_size(500) = 1`     |
| Demo 1 ordinary tests                                  | `rustc --edition 2021 --test tests.rs -o clamp_tests && ./clamp_tests` | `0`       | `4 passed; 0 failed; 2 ignored`                       |
| Demo 1 ignored tests (when missing tests are included) | `./clamp_tests --include-ignored`                                      | `101`     | `4 passed; 2 failed` with `left: 1` and `right: 100`  |
| Demo 1 Clippy                                          | `clippy-driver --edition 2021 clamp.rs`                                | `0`       | no warning                                            |
| Demo 2 proved build                                    | `rattle-run --proved demo2_dialect`                                    | `0`       | `clamp(500, 1, 100) = 1` and `page_size(500) = 1`     |
| Demo 3 buggy                                           | `rattle-run --proved demo3_contracts`                                  | `1`       | `clamp` has goals that its tactic does not prove      |
| Demo 3 fixed                                           | `rattle-run --proved demo3_contracts`                                  | `0`       | `clamp(500, 1, 100) = 100` and `page_size(500) = 100` |

Demo 1: `rustc` accepts the file. The ordinary tests pass. The ordinary tests do not include the missing tests. Include the missing tests result in failure. Clippy prints no warning.

Demo 2: the proved build succeeds. The program is safe. The large inputs still print the wrong value `1`.

Demo 3 buggy: the proved build refuses `clamp`. The log has no `clamp(500, 1, 100)` line.

Demo 3 fixed: the proved build succeeds. The large inputs print `100`.

# Run on your machine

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

The container starts in `/work`. `/work` is the `demo/` folder. Demo 1 source is in `/work/demo1_rust/`. Put compile and run in one quoted command.

## Demo 1: plain Rust

```bash
./scripts/enter-container.sh -lc 'cd /work/demo1_rust && rustc --edition 2021 clamp.rs -o clamp && ./clamp'
./scripts/enter-container.sh -lc 'cd /work/demo1_rust && rustc --edition 2021 --test tests.rs -o clamp_tests && ./clamp_tests'
./scripts/enter-container.sh -lc 'cd /work/demo1_rust && ./clamp_tests --include-ignored'
./scripts/enter-container.sh -lc 'cd /work/demo1_rust && clippy-driver --edition 2021 clamp.rs'
```

The demo run prints `clamp(500, 1, 100) = 1` and `page_size(500) = 1`. The ordinary tests pass. Read the ignored tests as missing tests. Including the missing tests results in a obvious failure. The failure shows `left: 1` and `right: 100`.

To capture the Demo 1 logs:

```bash
./scripts/enter-container.sh -lc '/scripts/capture-results.sh demo1'
```

## Demo 2: Rattle Rust dialect

```bash
./scripts/enter-container.sh -lc 'rattle-run --proved demo2_dialect'
```

The proved build succeeds on missing tests. The large inputs still print `1`.

## Demo 3: dialect plus contracts

`main` on this branch has the fixed high branch `y = hi`. To show the contract refusal, set the high branch in `demo/demo3_contracts/src/main.rt` to `y = lo`. Then run:

```bash
./scripts/enter-container.sh -lc 'rattle-run --proved demo3_contracts'
```

The proved build fails on `clamp` `ensures`. The exit code is `1`. The program does not run.

Then set the high branch back to `y = hi`. Run the same command. The proved build succeeds. The exit code is `0`. The large inputs print `100`.

Use `--proved`. Leave `--unproved` and `--axiom` unused.

## Capture all logs

`scripts/capture-results.sh all` needs the buggy Demo 3 source. The high branch must assign `y = lo`. After the fix, capture Demo 3 with:

```bash
./scripts/enter-container.sh -lc '/scripts/capture-results.sh demo3-fixed'
```
