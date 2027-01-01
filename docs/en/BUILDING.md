# Build and Install

Muesli keeps the musl `configure` and GNU Make build workflow. Build on a
POSIX-like system with a C compiler, binutils, GNU Make, and a shell.

## Native build

Configure a private prefix so the dynamic loader is installed alongside the
libraries:

```sh
./configure \
  --prefix="$HOME/opt/muesli" \
  --syslibdir="$HOME/opt/muesli/lib"
make -j"$(getconf _NPROCESSORS_ONLN)"
make install
```

The build creates `build/libmuesli.a` and `build/libmuesli.so` in the source
tree. The Make install target installs libc-compatible library names, headers,
the loader link, and the musl compiler wrapper under the configured prefix.
Set `DESTDIR` when staging a package:

```sh
make DESTDIR="$PWD/stage" install
```

`configure` creates `config.mak`; it is generated build state and should not
be committed. `./configure --help` lists the supported configuration options.

## Cross-compilation

Install a compiler and binutils for the target, then pass a matching target
triplet and tool prefix. For example:

```sh
CC=aarch64-linux-gnu-gcc \
AR=aarch64-linux-gnu-ar \
RANLIB=aarch64-linux-gnu-ranlib \
./configure --target=aarch64-linux-gnu \
  --prefix=/opt/muesli/aarch64 --syslibdir=/lib
make -j4
```

The compiler, archiver, ranlib, target triplet, endianness, and floating-point
ABI must agree. `arm` (soft-float) and `armhf` (hard-float) are different ABIs
and their binaries must not be mixed.

The 32-bit x86 instruction baseline starts at i486; 80386 is not supported.
CI builds and runs separate i486, i586, and i686 baselines with
`-march=i486`, `-march=i586`, and `-march=i686`, respectively. The
`i686-linux-gnu` cross-toolchain triplet selects the 32-bit x86 ABI; it does
not override each job's explicit instruction baseline.

## Windows hosts

For the MSYS2 UCRT GCC toolchain, run configure and make from an MSYS2 UCRT64
Bash or zsh terminal. PowerShell and Command Prompt do not provide the MSYS2
environment and dependencies expected by this toolchain. This workflow does
not make Muesli a native Windows-target libc.

## Runtime use

For a Muesli-linked program, ensure the target loader path selected at
configure time resolves to Muesli's `libc.so`. Existing musl dynamic
applications can use the same path when their architecture and ABI match.
See [compatibility](COMPATIBILITY.md) before replacing a system libc.
