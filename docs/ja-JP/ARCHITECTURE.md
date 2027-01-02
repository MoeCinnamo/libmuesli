# ソース構成とアーキテクチャ

Muesli は musl の configure、Make ビルドシステム、アーキテクチャ構成を維持します。非公開実装モジュールは責務ごとに `internal/` 直下へ配置します。

## 主なディレクトリ

| パス | 役割 |
| --- | --- |
| `internal/<module>/` | 責務ごとに構成した libc 実装モジュールとアロケーターのソース |
| `internal/core/` | libc の共有状態とバージョン情報 |
| `internal/compat/` | アーキテクチャごとに選択する互換実装 |
| `internal/crt/` | ツールチェーン向けにインストールする起動オブジェクトのソース |
| `internal/ldso/api/` | 動的リンカーの libc エントリーポイント |
| `internal/ldso/runtime/` | 動的リンカーのランタイム実装 |
| `internal/include/` | ビルド専用の転送ヘッダー |
| `internal/scan/` | stdio と stdlib が共有する整数・浮動小数点スキャナー |
| `internal/sync/` | atomic、futex、ロックの実装 |
| `internal/syscall/` | 低レベル syscall インターフェースと結果処理 |
| `arch/<arch>/` | システムコール、ABI、型、アセンブリ、アーキテクチャ設定 |
| `arch/generic/` | アーキテクチャ共通の低レベル定義 |
| `include/` | 外部利用者向けにインストールする libc 公開ヘッダー |
| `tools/` | configure、ビルド補助プログラム、スクリプト |
| `build/` | 生成オブジェクト、ライブラリ、`libmuesli` 別名 |

`build/` は生成物用ディレクトリです。`internal/` 直下には実装ファイルを置かず、非公開ヘッダーは所有するパッケージのソースと同じ場所に置きます。パッケージ間の include ではパッケージパスを明示します。ホワイトボックス C テストは `internal/<module>/tests/` に置き、ファイル名を `*.test.c` とします。ブラックボックステストは `tests/<module>/` に置きます。公開ヘッダーは `include/` にあり、`internal/` の非公開実装は外部 API ではありません。アーキテクチャ ABI 定義とアーキテクチャ固有のソースパスは引き続き `arch/` に置きます。

## アーキテクチャターゲット

configure は `arch/` に対応する x86_64、x32、32-bit x86（i486 以降）、ARM、AArch64、LoongArch64、m68k、MIPS、MIPS64、MIPS n32、MicroBlaze、OpenRISC、PowerPC、PowerPC64、RISC-V 32/64、SuperH、S390X の各系列を認識します。エンディアンと浮動小数点 ABI のバリアントは、ターゲットコンパイラとそのオプションで選択されます。保持されている `arch/i386/` ディレクトリは musl の 32-bit x86 ABI 実装を示し、80386 命令基準のサポートを意味しません。

CI の実行時マトリクスは x86_64、i486・i586・i686 の各命令基準を使う 32-bit x86、ARM ソフトフロート、ARM ハードフロート、AArch64、MIPS リトルエンディアン、PowerPC、PowerPC64 リトルエンディアン、RISC-V 64、S390X、m68k を実行します。x86 の各ジョブは異なる `-march` 値を使い、ビルド前にコンパイラの実効基準を検証します。その他の認識済みターゲットはクロスコンパイルできますが、このマトリクスによる実行時検証を保証しません。

## ビルド成果物

`make` は musl 互換の静的・動的 libc 成果物の別名として `build/libmuesli.a` と `build/libmuesli.so` を作成します。インストール成果物には標準の `libc.a`、`libc.so`、ヘッダー、`ld-musl-<arch>.so.1` ローダーパスが含まれ、既存の musl ツールチェーンやアプリケーションで利用できます。
