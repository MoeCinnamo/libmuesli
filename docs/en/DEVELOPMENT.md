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

Keep implementation and private headers together in their functional
`internal/<module>/` package. Put white-box tests in
`internal/<module>/tests/<name>.test.c`; black-box tests belong under
`tests/<module>/` and must exercise installed public/runtime behavior.

The `tests/compat/` sources form a black-box test. The runner
`scripts/tests/run-musl-compat.sh` expects the target compiler, archiver,
ranlib, QEMU user-mode executable, and target triplet in its `TARGET_*`
environment variables. It fetches and verifies upstream musl 1.2.6 as the
pinned ABI reference, builds both libcs, and runs a musl-built program through
Muesli's staged loader. The test program and probe disable compiler-default
stack protection so toolchain hardening does not add an unrelated
`__stack_chk_fail_local` link dependency. GitHub Actions supplies these
variables for the architecture matrix.

## CI and releases

`.github/workflows/ci.yml` runs for pull requests, pushes to `master`, and
manual dispatches. It builds static and shared libraries, runs the ABI test on
the architecture matrix, uploads one staged package per target, then uploads
the combined packages and `SHA256SUMS` as a workflow artifact retained for 14
days. The MIPS little-endian matrix entry uses Ubuntu 24.04 for its cross
compiler. GitHub Actions dependencies use exact version tags, not commit
hashes. Tag pushes do not start CI. A manual dispatch requires the existing
GitHub Release tag matching `v<VERSION>`; after all matrix jobs pass, the
workflow uploads the combined packages and checksum manifest to that release.
It does not create a GitHub Release. Manual dispatch also requires a
prerelease choice, which is applied to the existing release after its assets
are uploaded; the input defaults to true for the current development version.

An independent x86_64 job builds the upstream musl reference with GCC and
Muesli with Clang 21 source-based coverage instrumentation. The coverage-only
Muesli build links the matching compiler-rt 21 profile runtime, runs the same
musl ABI test, and uses `llvm-profdata-21` and `llvm-cov-21` to create HTML and
LCOV reports. The compatibility runner builds a PIC adapter with the upstream
musl wrapper for compiler-rt's glibc fortify formatting calls; it forwards
them to Muesli's `vfprintf` and `vsnprintf` and is linked only in the coverage
job.
The separate workflow artifact is retained for 14 days and is not included in
architecture packages or GitHub Release assets. Dependabot checks GitHub
Actions references weekly.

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
