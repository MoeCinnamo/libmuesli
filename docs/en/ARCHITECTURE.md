# Source Layout and Architectures

Muesli keeps the musl configure and Make build system and architecture layout.
Private implementation modules are grouped directly under `internal/` by
responsibility.

## Main directories

| Path | Responsibility |
| --- | --- |
| `internal/<module>/` | libc implementation modules and allocator sources, grouped by responsibility |
| `internal/core/` | process-wide libc state and version data |
| `internal/compat/` | compatibility implementations selected by architecture |
| `internal/crt/` | startup-object sources installed for toolchains |
| `internal/ldso/api/` | dynamic-linker libc entry points |
| `internal/ldso/runtime/` | dynamic-linker runtime implementation |
| `internal/include/` | build-only forwarding headers |
| `internal/scan/` | integer and floating-point scanners shared by stdio and stdlib |
| `internal/sync/` | atomic, futex, and lock primitives |
| `internal/syscall/` | raw syscall interface and result handling |
| `arch/<arch>/` | syscall, ABI, type, assembly, and architecture configuration |
| `arch/generic/` | architecture-independent low-level definitions |
| `include/` | public libc headers installed for consumers |
| `tools/` | configure/build helper programs and scripts |
| `build/` | generated objects, libraries, and `libmuesli` aliases |

`build/` is generated output. The `internal/` root contains no implementation
files: each private header is kept with its owning package, and package-to-
package includes name the package explicitly. White-box C tests belong under
`internal/<module>/tests/` and use the `*.test.c` suffix. Black-box tests stay
under `tests/<module>/`. The public headers are under `include/`; private
implementation under `internal/` is not an external API. Architecture-specific
ABI definitions and source paths remain under `arch/`.

## Architecture targets

The configure script recognizes the architecture families represented in
`arch/`: x86_64, x32, 32-bit x86 (i486 and newer), ARM, AArch64, LoongArch64,
m68k, MIPS, MIPS64, MIPS n32, MicroBlaze, OpenRISC, PowerPC, PowerPC64,
RISC-V 32/64, SuperH, and S390X. Endianness and floating-point ABI variants
are selected by the target compiler and its flags. The retained `arch/i386/`
directory names the musl 32-bit x86 ABI implementation; it does not indicate
support for the 80386 instruction baseline.

The CI runtime matrix exercises x86_64, 32-bit x86 at the i486, i586, and i686
instruction baselines, ARM soft-float, ARM hard-float, AArch64, MIPS
little-endian, PowerPC, PowerPC64 little-endian, RISC-V 64, S390X, and m68k.
The x86 jobs use distinct `-march` values and verify the effective compiler
baseline before building. Other recognized targets may be cross-compiled,
but are not claimed to have runtime coverage in this matrix.

## Build artifacts

`make` produces `build/libmuesli.a` and `build/libmuesli.so` as aliases of the
musl-compatible static and shared libc outputs. Installed artifacts retain
the standard `libc.a`, `libc.so`, headers, and `ld-musl-<arch>.so.1` loader
path so existing musl-oriented toolchains and applications can use them.
