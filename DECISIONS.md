# Architecture and Build Decisions

## Index

- ADR-002: Internal package boundaries and coverage reporting
- ADR-001: Multi-architecture runtime and musl ABI verification

## ADR-002: Internal package boundaries and coverage reporting

Date: 2027-01-02
Updated: 2027-02-19

Status: Accepted

### Context

Muesli retains musl's configure and Make build system, but private
implementation files need package boundaries that make ownership clear.
Moving source files must not change the public libc interface, architecture
paths, or musl-compatible outputs. CI also needs an observable coverage
artifact without presenting runtime compatibility coverage as complete
unit-test coverage.

### Decision

Group private `.c` files and their implementation headers by responsibility
under `internal/<module>/`; do not keep implementation `.c` or `.h` files
directly in the `internal/` root. Keep build-only forwarding headers under
`internal/include/`. Preserve the existing architecture-specific sources and
musl configure/Make build flow.

Place white-box tests under the owning package's
`internal/<module>/tests/` directory and name each C test `*.test.c`. Keep
black-box tests under root `tests/<module>/`, with shell runners under
`scripts/tests/`. Put architecture-specific implementations under the
architecture subdirectory of their owning module (for example,
`internal/core/i386/`) so the Makefile's architecture replacement rule selects
them instead of compiling the generic implementation alongside them.

Add a separate x86_64 GitHub Actions job that builds the upstream musl
reference with the target GCC and builds Muesli with Clang source-based
coverage instrumentation. Link Clang's compiler-rt profile runtime into the
instrumented Muesli library, run the existing musl ABI compatibility test
through the Muesli loader, and use `llvm-profdata` and `llvm-cov` to produce
HTML and LCOV reports. Upload them as a workflow artifact with a 14-day
retention period, separate from architecture packages and GitHub Release
assets. Pin this CI toolchain to Clang/LLVM 21 and compiler-rt 21. Resolve the
x86_64 profile runtime with `clang-21 --print-file-name` and use
`llvm-profdata-21` and `llvm-cov-21` so compiler, runtime, and report tools
cannot drift independently with the runner's default LLVM version. The
coverage runner compiles a PIC-only compatibility object with the upstream
musl wrapper to adapt compiler-rt's `__vfprintf_chk` and `__vsnprintf_chk`
calls to Muesli's standard stdio functions. Append that object after the
profile archive and keep it out of normal architecture jobs and packages.

### Rationale

Responsibility-based directories keep related implementation and private
interfaces together while preserving the upstream build's wildcard source
discovery. Architecture subdirectories under each module let the existing
replacement rule pair an architecture implementation with its generic
counterpart. Dedicated test locations distinguish package-level white-box
checks from consumer-facing compatibility checks. Running the established
musl-built program against an instrumented Muesli shared library provides
coverage evidence for exercised runtime paths without changing production
build outputs. Clang's profile runtime avoids linking GCC's host `libgcov`
into the freestanding libc. Resolving the profile runtime through the
versioned compiler driver avoids assuming its installation directory; using
the matching report tools keeps coverage processing aligned with the
instrumentation format emitted by the same Clang release. A coverage-only
adapter resolves the profile runtime's glibc fortify references without
adding those symbols or a glibc dependency to production Muesli builds.

### Alternatives

- Keep shared private headers at the `internal/` root: rejected because it
  obscures ownership and encourages package-agnostic includes.
- Put white-box and black-box tests together: rejected because they have
  different access and validation boundaries.
- Include coverage reports in release packages: rejected because reports are
  CI diagnostics, not runtime deliverables.

### Trade-offs and risks

The current report covers only code reached by the x86_64 compatibility test;
it does not measure every function, architecture, or white-box test. Coverage
instrumentation and its profile runtime are limited to this CI job and must
not leak into release artifacts. The existing wildcard build discovery means
moving a source file can silently change target selection if its module path
is outside the Makefile's source search pattern.

## ADR-001: Multi-architecture runtime and musl ABI verification

Date: 2027-01-01

Status: Accepted

### Context

Muesli retains the musl configure and Make build system and aims to produce
usable static and dynamic libc artifacts for multiple Linux architectures.
Compilation alone does not verify that an architecture-specific loader starts
applications or that applications built with the corresponding musl release
can use the resulting libc.

### Decision

GitHub Actions runs CI targets on Ubuntu 26.04, except for MIPS little-endian,
which uses Ubuntu 24.04 for its GNU cross compiler. Each target builds with its
GNU cross compiler and executes an application under QEMU user mode. The
compatibility application and a runtime-loaded shared object are built with
the official musl 1.2.6 release as a pinned ABI reference, independently of
the Muesli project `VERSION`. The test is launched through the
Muesli-installed musl-compatible ELF interpreter and checks libc calls,
pthread/TLS behavior, dynamic loading, and the traditional DES `crypt` result.

Actions dependencies use explicit version tags rather than commit hashes.

Libc implementation modules and allocator sources are organized directly
under `internal/<module>/`. Compatibility code, startup-object sources, and
dynamic-linker code live in `internal/compat/`, `internal/crt/`, and
`internal/ldso/`, respectively. Private headers are kept with their owning
modules; build-only forwarding headers remain under `internal/include/`.
Public headers remain under `include/`, and architecture-specific ABI
definitions and implementation paths remain under `arch/`.

CI covers x86_64, 32-bit x86 at distinct i486, i586, and i686 instruction
baselines, ARM soft-float, ARM hard-float, AArch64, MIPS little-endian,
PowerPC, PowerPC64 little-endian, RISC-V 64, S390X, and m68k. The 80386
instruction baseline is unsupported. The x86 jobs use the Debian
`i686-linux-gnu` cross-toolchain for the shared 32-bit ABI, pass a matching
`-march` option, and verify the compiler's effective instruction baseline.
The PowerPC and PowerPC64 little-endian jobs pass `-mlong-double-64` to both
musl builds and compatibility binaries so the compiler ABI matches the
project's binary64 `long double` definitions.
Pull requests and pushes to `master` run CI; tag pushes do not. Every
successful workflow aggregates the architecture packages and checksum
manifest into a downloadable workflow artifact. A manual dispatch can upload
those files to an existing GitHub Release whose tag matches the source
`VERSION`; it does not create a release. The dispatch requires a prerelease
choice and applies it to the existing release after uploading its assets.

### Rationale

Using a pinned upstream musl release avoids confusing compiler or header
incompatibility with Muesli ABI behavior and keeps the compatibility baseline
independent from Muesli's release number. Ubuntu 24.04 provides the MIPS
little-endian cross compiler required by that matrix entry. PowerPC cross
compilers may default to a `long double` representation that does not match
musl's headers, so both PowerPC targets use the supported binary64 mode
consistently for the upstream reference, Muesli, and test executables.
Keeping private implementation modules under one internal boundary while
grouping source and headers by responsibility makes package ownership visible
without changing public headers, architecture ABI paths, installed names, or
musl-compatible build outputs.
Launching through the interpreter path in a staged Muesli root tests the
normal dynamic execution path rather than merely invoking a compiler or
inspecting an ELF file. QEMU user mode provides repeatable execution on hosted
x86_64 runners.

### Alternatives

- Compile only: rejected because it does not exercise the loader or runtime.
- Test only native x86_64: rejected because it misses architecture-specific
  calling conventions, TLS, syscalls, and loader paths.
- Build upstream musl applications with the Muesli headers and libraries:
  rejected because that would not independently test applications produced by
  the original musl release.
- Add native hardware runners: deferred because they increase maintenance and
  runner availability requirements.

### Trade-offs and risks

QEMU user mode validates userspace execution, not physical hardware behavior,
kernel-specific differences, or every optional ABI variant. The matrix is a
representative set of targets, not every architecture directory in the
repository. The musl release used for ABI comparison may have security
advisories; compatibility results are not a security certification. Static
applications embed their libc and are outside the dynamic-replacement test.
