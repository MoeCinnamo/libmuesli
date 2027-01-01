# 建置與安裝

Muesli 沿用 musl 的 `configure` 與 GNU Make 建置流程。請在類 POSIX 系統上準備 C 編譯器、binutils、GNU Make 與 shell。

## 本機建置

建議設定獨立安裝前綴，並將動態載入器安裝於同一前綴：

```sh
./configure \
  --prefix="$HOME/opt/muesli" \
  --syslibdir="$HOME/opt/muesli/lib"
make -j"$(getconf _NPROCESSORS_ONLN)"
make install
```

建置會在原始碼樹的 `build/libmuesli.a` 與 `build/libmuesli.so` 產生靜態及動態函式庫別名。`make install` 會在設定的前綴下安裝 libc 相容函式庫名稱、標頭檔、載入器連結及 musl 編譯器包裝程式。封裝時可設定 `DESTDIR`：

```sh
make DESTDIR="$PWD/stage" install
```

`configure` 會產生 `config.mak`，這是不可提交的建置狀態檔。可執行 `./configure --help` 查看設定選項。

## 交叉編譯

先安裝目標平台的編譯器與 binutils，再指定相符的目標三元組及工具前綴。例如：

```sh
CC=aarch64-linux-gnu-gcc \
AR=aarch64-linux-gnu-ar \
RANLIB=aarch64-linux-gnu-ranlib \
./configure --target=aarch64-linux-gnu \
  --prefix=/opt/muesli/aarch64 --syslibdir=/lib
make -j4
```

編譯器、歸檔器、ranlib、目標三元組、端序及浮點 ABI 必須一致。`arm`（軟浮點）與 `armhf`（硬浮點）是不同 ABI，不可混用其程式或函式庫。

musl 的 i386 移植要求至少採用 i486 指令集。因此本專案以 `-march=i486` 建置及測試 i386 ABI；i586 與 i686 則使用各自對應的 CPU 選項。

## Windows 主機

使用 MSYS2 UCRT GCC 工具鏈時，必須在 MSYS2 UCRT64 的 Bash 或 zsh 終端執行 configure 與 make。PowerShell 和命令提示字元不具備此工具鏈所需的 MSYS2 環境與相依項目。此建置方式不代表 Muesli 是原生 Windows 目標 libc。

## 執行階段使用

Muesli 程式必須確保 configure 選定的目標載入器路徑指向 Muesli 的 `libc.so`。架構及 ABI 相符的既有 musl 動態程式也可使用該路徑。替換系統 libc 前請先閱讀[相容性說明](COMPATIBILITY.md)。
