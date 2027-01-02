#!/bin/sh

set -eu

: "${TARGET_TRIPLET:?set the target GNU triplet}"
: "${TARGET_CC:?set the target C compiler}"
: "${TARGET_AR:?set the target archiver}"
: "${TARGET_RANLIB:?set the target ranlib}"
: "${TARGET_QEMU:?set the QEMU user-mode executable}"

TARGET_CFLAGS=${TARGET_CFLAGS:-}
TARGET_QEMU_CPU=${TARGET_QEMU_CPU:-}
MUESLI_CC=${MUESLI_CC:-$TARGET_CC}
MUESLI_LIBCC=${MUESLI_LIBCC:-}
MUESLI_CFLAGS=${MUESLI_CFLAGS:-$TARGET_CFLAGS}
LLVM_PROFDATA=${LLVM_PROFDATA:-llvm-profdata}
LLVM_COV=${LLVM_COV:-llvm-cov}
JOBS=${JOBS:-2}
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
# Keep the ABI reference independent from the Muesli project version.
UPSTREAM_MUSL_VERSION=1.2.6
WORK=$(mktemp -d "${TMPDIR:-/tmp}/muesli-compat.XXXXXX")
trap 'rm -rf "$WORK"' EXIT HUP INT TERM

UPSTREAM_ARCHIVE="$WORK/musl-$UPSTREAM_MUSL_VERSION.tar.gz"
UPSTREAM_SIGNATURE="$UPSTREAM_ARCHIVE.asc"
UPSTREAM_KEY="$WORK/musl.pub"
UPSTREAM_SOURCE="$WORK/musl-$UPSTREAM_MUSL_VERSION"
UPSTREAM_BUILD="$WORK/upstream-build"
UPSTREAM_PREFIX="$WORK/upstream-prefix"
UPSTREAM_ROOT="$WORK/upstream-root"
MUESLI_BUILD="$WORK/muesli-build"
MUESLI_ROOT="$WORK/muesli-root"
TEST_APP="$WORK/compat-test"
TEST_DSO="$WORK/libmuesli-compat-probe.so"

curl -fsSL "https://musl.libc.org/releases/musl-$UPSTREAM_MUSL_VERSION.tar.gz" \
	-o "$UPSTREAM_ARCHIVE"
curl -fsSL "https://musl.libc.org/releases/musl-$UPSTREAM_MUSL_VERSION.tar.gz.asc" \
	-o "$UPSTREAM_SIGNATURE"
curl -fsSL https://musl.libc.org/musl.pub -o "$UPSTREAM_KEY"

GNUPGHOME="$WORK/gnupg"
export GNUPGHOME
mkdir -m 700 "$GNUPGHOME"
gpg --batch --import "$UPSTREAM_KEY"
KEY_FINGERPRINT=$(gpg --batch --with-colons --fingerprint \
	836489290BB6B70F99FFDA0556BCDB593020450F \
	| awk -F: '$1 == "fpr" { print $10; exit }')
test "$KEY_FINGERPRINT" = 836489290BB6B70F99FFDA0556BCDB593020450F
gpg --batch --verify "$UPSTREAM_SIGNATURE" "$UPSTREAM_ARCHIVE"
tar -xzf "$UPSTREAM_ARCHIVE" -C "$WORK"

mkdir "$UPSTREAM_BUILD"
(
	cd "$UPSTREAM_BUILD"
	CC="$TARGET_CC" AR="$TARGET_AR" RANLIB="$TARGET_RANLIB" \
		CFLAGS="$TARGET_CFLAGS" \
		"$UPSTREAM_SOURCE/configure" \
		--srcdir="$UPSTREAM_SOURCE" \
		--target="$TARGET_TRIPLET" \
		--prefix="$UPSTREAM_PREFIX" \
		--syslibdir=/lib \
		--enable-wrapper=gcc
	make -j"$JOBS"
	make DESTDIR="$UPSTREAM_ROOT" install
)
mkdir -p "$UPSTREAM_PREFIX"
cp -R "$UPSTREAM_ROOT$UPSTREAM_PREFIX/." "$UPSTREAM_PREFIX/"

if test -n "${COVERAGE_OUTPUT:-}"; then
	COVERAGE_SHIMS="$WORK/coverage-runtime-shims.o"
	"$UPSTREAM_PREFIX/bin/musl-gcc" $TARGET_CFLAGS \
		-D_POSIX_C_SOURCE=200809L -std=c11 -fno-stack-protector \
		-fno-builtin -fPIC -c \
		-o "$COVERAGE_SHIMS" \
		"$ROOT/tests/compat/coverage_runtime_shims.c"
	MUESLI_LIBCC="$MUESLI_LIBCC $COVERAGE_SHIMS"
fi

mkdir "$MUESLI_BUILD"
(
	cd "$MUESLI_BUILD"
	CC="$MUESLI_CC" AR="$TARGET_AR" RANLIB="$TARGET_RANLIB" \
		CFLAGS="$MUESLI_CFLAGS" \
		"$ROOT/configure" \
		--srcdir="$ROOT" \
		--target="$TARGET_TRIPLET" \
		--prefix=/usr \
		--syslibdir=/lib \
		--enable-wrapper=gcc \
		"LIBCC=$MUESLI_LIBCC"
	make -j"$JOBS"
)

test -s "$MUESLI_BUILD/build/libmuesli.a"
test -s "$MUESLI_BUILD/build/libmuesli.so"

"$UPSTREAM_PREFIX/bin/musl-gcc" $TARGET_CFLAGS \
	-fno-stack-protector -D_POSIX_C_SOURCE=200809L -std=c11 -O2 \
	-pthread -ldl -o "$TEST_APP" "$ROOT/tests/compat/compat_test.c"
"$UPSTREAM_PREFIX/bin/musl-gcc" $TARGET_CFLAGS \
	-fno-stack-protector -D_POSIX_C_SOURCE=200809L -std=c11 -O2 \
	-fPIC -shared -o "$TEST_DSO" "$ROOT/tests/compat/probe.c"

INTERPRETER=$(readelf -l "$TEST_APP" \
	| sed -n 's/.*Requesting program interpreter: \(.*\)]/\1/p')
test -n "$INTERPRETER"
make -C "$MUESLI_BUILD" DESTDIR="$MUESLI_ROOT" install
LOADER_PATH="$MUESLI_ROOT$INTERPRETER"
# The installed absolute link points outside DESTDIR, so make it stage-relative for QEMU.
rm -f "$LOADER_PATH"
ln -s ../usr/lib/libc.so "$LOADER_PATH"
test -e "$LOADER_PATH"

if test -n "${COVERAGE_OUTPUT:-}"; then
	mkdir -p "$COVERAGE_OUTPUT"
	LLVM_PROFILE_FILE="$COVERAGE_OUTPUT/muesli-%p.profraw"
	export LLVM_PROFILE_FILE
	TEST_DIR=$MUESLI_BUILD
	TEST_DSO_ARG=$TEST_DSO
else
	TEST_DIR=$WORK
	TEST_DSO_ARG="./$(basename "$TEST_DSO")"
fi

(
	cd "$TEST_DIR"
	if test -n "$TARGET_QEMU_CPU"; then
		"$TARGET_QEMU" -cpu "$TARGET_QEMU_CPU" -L "$MUESLI_ROOT" \
			"$TEST_APP" "$TEST_DSO_ARG"
	else
		"$TARGET_QEMU" -L "$MUESLI_ROOT" \
			"$TEST_APP" "$TEST_DSO_ARG"
	fi
)

if test -n "${COVERAGE_OUTPUT:-}"; then
	"$LLVM_PROFDATA" merge -sparse "$COVERAGE_OUTPUT"/muesli-*.profraw \
		-o "$COVERAGE_OUTPUT/muesli.profdata"
	"$LLVM_COV" show "$MUESLI_BUILD/build/libmuesli.so" \
		--instr-profile="$COVERAGE_OUTPUT/muesli.profdata" \
		--format=html --output-dir="$COVERAGE_OUTPUT/html"
	"$LLVM_COV" export "$MUESLI_BUILD/build/libmuesli.so" \
		--instr-profile="$COVERAGE_OUTPUT/muesli.profdata" \
		--format=lcov > "$COVERAGE_OUTPUT/coverage.lcov"
	"$LLVM_COV" report "$MUESLI_BUILD/build/libmuesli.so" \
		--instr-profile="$COVERAGE_OUTPUT/muesli.profdata" \
		> "$COVERAGE_OUTPUT/summary.txt"
fi

if test -n "${PACKAGE_OUTPUT:-}"; then
	PACKAGE_ROOT="$WORK/package-root"
	mkdir -p "$PACKAGE_ROOT/usr/lib" "$(dirname "$PACKAGE_OUTPUT")"
	make -C "$MUESLI_BUILD" DESTDIR="$PACKAGE_ROOT" install
	cp "$MUESLI_BUILD/build/libmuesli.a" "$MUESLI_BUILD/build/libmuesli.so" \
		"$PACKAGE_ROOT/usr/lib/"
	tar -C "$PACKAGE_ROOT" -czf "$PACKAGE_OUTPUT" .
fi

printf '%s\n' "musl $UPSTREAM_MUSL_VERSION compatibility passed for $TARGET_TRIPLET"
