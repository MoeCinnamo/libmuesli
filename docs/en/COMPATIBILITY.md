# Runtime Compatibility

Muesli is derived from musl and keeps its libc interfaces, architecture
layout, and musl-compatible dynamic-loader naming. Compatibility must be
checked for the target architecture and ABI; a successful compile alone does
not establish runtime compatibility.

## Existing musl applications

The CI compatibility test downloads and verifies upstream musl 1.2.6 as a
pinned ABI reference, independently of the Muesli project `VERSION`. It builds
a dynamic application and a shared object with that release's `musl-gcc`,
stages Muesli's standard loader path, and executes the application under QEMU
using that Muesli loader.

The test exercises libc allocation and file I/O, time, errno, pthread creation
and thread-local storage, `dlopen`/`dlsym`, and the legacy DES `crypt` result.
The workflow currently runs this test for x86_64, 32-bit x86 at the i486,
i586, and i686 instruction baselines, ARM, ARM hard-float, AArch64, MIPS
little-endian, PowerPC, PowerPC64 little-endian, RISC-V 64, S390X, and m68k.
The MIPS little-endian job uses Ubuntu 24.04; the other architecture jobs use
Ubuntu 26.04.

This is representative ABI coverage, not a guarantee for every musl program,
architecture variant, kernel, or optional extension. A program and its
libraries must agree on architecture, endianness, floating-point ABI, and
instruction baseline. Applications using glibc-private interfaces or
nonstandard assumptions are outside the compatibility claim.

Static musl applications contain their libc implementation in the executable;
they cannot be switched to Muesli by replacing a loader or shared library.
The CI claim is specifically about dynamically linked applications.

## DES behavior

Traditional two-character-salt DES behavior remains part of the compatibility
surface. CI checks that `crypt("password", "ab")` returns
`abJnggxhB/yWI`. DES crypt is retained for legacy compatibility only and is
not suitable for protecting new passwords.

## Scope of evidence

QEMU user-mode execution exercises userspace ABI and loader behavior. It does
not replace testing on physical hardware or across different Linux kernels.
See [security](SECURITY.md); passing compatibility CI is not a security audit.
