# Development and CI

Keep the musl build system and architecture paths working while moving only
the selected private code into cohesive `internal/` modules. Do not expose
private headers as a public API or change vendored/upstream files without
reviewing their notices and recording the decision.

## Local build

Use `./configure` to generate `config.mak`, then build with GNU Make. When
changing C code, compile with the intended target toolchain before running
focused tests. Keep architecture flags consistent between the libc and
consuming applications.

The `tests/compat/` sources form a black-box test. The runner
`scripts/tests/run-musl-compat.sh` expects the target compiler, archiver,
ranlib, QEMU user-mode executable, and target triplet in its `TARGET_*`
environment variables. It fetches and verifies upstream musl 1.2.6 as the
pinned ABI reference, builds both libcs, and runs a musl-built program through
Muesli's staged loader. GitHub Actions supplies these variables for the
architecture matrix.

## CI and releases

`.github/workflows/ci.yml` runs on Ubuntu 26.04, builds static and shared
libraries, runs the ABI test on the architecture matrix, and uploads one
staged package per target. The MIPS little-endian matrix entry uses Ubuntu
24.04 for its cross compiler. GitHub Actions dependencies use exact version
tags, not commit hashes. The current `VERSION` is `0.1.0-dev`; tags of the
form `v<VERSION>` publish the tested packages and a SHA-256 manifest, and
hyphenated versions are published as GitHub prereleases.
`.github/workflows/codeql.yml` performs C/C++ static analysis; Dependabot
checks GitHub Actions references weekly.

The matrix uses QEMU user mode; all targets run on Ubuntu 26.04 except MIPS
little-endian, which runs on Ubuntu 24.04. A passing job demonstrates that its
test program ran for that target; it is not evidence for architectures omitted
from the matrix or for physical hardware.

## Changes and notices

Keep architecture and ABI changes narrow. Update the multilingual architecture
and compatibility guides when support or CI coverage changes. Record
architecture, build-toolchain, and dependency decisions in the root
[DECISIONS.md](../../DECISIONS.md). Preserve upstream copyrights and license
notices in [NOTICE](../../NOTICE).
