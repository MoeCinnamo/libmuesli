# Muesli libc

[English](README.md) | [简体中文](README_zh-CN.md) | [繁體中文](README_zh-TW.md) | [日本語](README_ja-JP.md)

Muesli libc is a libc project based on musl libc. Its name comes from muesli: distinct grains that can be freely combined. That image captures the project's guiding idea: a libc made from clear, composable parts.

The source tree is organized around libc responsibilities and architecture-specific implementations. Private implementation modules live directly under `internal/`, grouped by responsibility; shared private headers stay internal, while public headers remain under `include/` and architecture-specific code remains under `arch/`. Muesli builds on musl's compact, standards-focused foundation while exploring how libc components can be selected and combined to suit different systems. The current build workflow remains the one provided by this musl-derived source tree; the composability idea is a design direction, not a claim that every component is already exposed as an independently selectable package.

## Documentation

See the [English documentation](docs/en/README.md) for build instructions,
architecture support, musl application compatibility, development, and
security notes. Other languages are indexed in [docs/README.md](docs/README.md).

## License and acknowledgments

Muesli libc is distributed under the MIT License; see [LICENSE](LICENSE). This project is based on musl libc and gratefully acknowledges its developers and contributors. [NOTICE](NOTICE) preserves musl's original license and attribution information, including notices for third-party components.
