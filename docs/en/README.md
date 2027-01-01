# Muesli libc

Muesli libc is a libc project based on musl libc. Its name comes from muesli:
grains remain distinct and can be freely combined. The image reflects the
project's direction: a libc made from clear, composable parts.

The project retains musl's configure and Make build system and most of its
architecture-specific source layout. Private implementation modules are
grouped directly under `internal/` by responsibility; public headers remain
under `include/`, and architecture-specific code remains under `arch/`.

## Guides

- [Build and install](BUILDING.md)
- [Source layout and architecture targets](ARCHITECTURE.md)
- [Runtime and musl application compatibility](COMPATIBILITY.md)
- [Development and CI](DEVELOPMENT.md)
- [Security policy and upstream advisories](SECURITY.md)

## License

Muesli is distributed under the MIT License. The upstream musl license,
attribution, and third-party notices are preserved in the root [NOTICE](../../NOTICE).
