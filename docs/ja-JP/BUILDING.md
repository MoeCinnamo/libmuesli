# ビルドとインストール

Muesli は musl の `configure` と GNU Make によるビルド手順を使用します。POSIX 系の環境に C コンパイラ、binutils、GNU Make、シェルを用意してください。

## ネイティブビルド

専用のインストール先を設定し、動的ローダーも同じ場所にインストールします。

```sh
./configure \
  --prefix="$HOME/opt/muesli" \
  --syslibdir="$HOME/opt/muesli/lib"
make -j"$(getconf _NPROCESSORS_ONLN)"
make install
```

ビルドするとソースツリーの `build/libmuesli.a` と `build/libmuesli.so` に静的・動的ライブラリの別名が作られます。`make install` は設定したインストール先に libc 互換のライブラリ名、ヘッダー、ローダーリンク、musl コンパイララッパーを配置します。パッケージ作成時は `DESTDIR` を指定できます。

```sh
make DESTDIR="$PWD/stage" install
```

`configure` は生成ファイル `config.mak` を作成します。これはビルド状態ファイルであり、コミットしないでください。設定項目は `./configure --help` で確認できます。

## クロスコンパイル

ターゲット用のコンパイラと binutils をインストールし、一致するターゲットトリプルとツール接頭辞を指定します。

```sh
CC=aarch64-linux-gnu-gcc \
AR=aarch64-linux-gnu-ar \
RANLIB=aarch64-linux-gnu-ranlib \
./configure --target=aarch64-linux-gnu \
  --prefix=/opt/muesli/aarch64 --syslibdir=/lib
make -j4
```

コンパイラ、アーカイバー、ranlib、ターゲットトリプル、エンディアン、浮動小数点 ABI を一致させてください。`arm`（ソフトフロート）と `armhf`（ハードフロート）は異なる ABI であり、相互に混在できません。

32-bit x86 の命令基準は i486 以上であり、80386 命令セットはサポートしません。CI は `-march=i486`、`-march=i586`、`-march=i686` をそれぞれ使ってビルドと実行を行います。`i686-linux-gnu` クロスツールチェーンのトリプルは 32-bit x86 ABI を選択するためのものです。各ジョブで明示する `-march` が命令基準を決めるため、i486/i586 のビルドが i686 基準になることはありません。

## Windows ホスト

MSYS2 UCRT GCC ツールチェーンを使う場合、configure と make は MSYS2 UCRT64 の Bash または zsh 端末から実行してください。PowerShell とコマンドプロンプトには、このツールチェーンが必要とする MSYS2 環境と依存関係がありません。この手順は Muesli がネイティブ Windows 向け libc であることを意味しません。

## 実行時の利用

Muesli でリンクしたプログラムでは、configure 時に選択したターゲットローダーのパスが Muesli の `libc.so` を指すようにしてください。アーキテクチャと ABI が一致する既存の musl 動的アプリケーションも同じパスを利用できます。システム libc の置き換え前に[互換性](COMPATIBILITY.md)を確認してください。
