# 原始碼配置與架構

Muesli 目前保留 musl 的原始碼組織與建置系統。目錄整理採漸進方式，以維持既有 musl 建置流程及各架構程式碼可用。

## 主要目錄

| 路徑 | 職責 |
| --- | --- |
| `src/` | 依 API 領域組織的 libc 實作 |
| `internal/libc/` | 移入此處的部分 libc 私有標頭檔與實作 |
| `arch/<arch>/` | 系統呼叫、ABI、型別、組合語言及架構設定 |
| `arch/generic/` | 與架構無關的底層定義 |
| `include/` | 安裝供外部使用的 libc 公開標頭檔 |
| `crt/` | 可執行檔與共享物件的啟動物件 |
| `ldso/` | 動態連結器實作 |
| `compat/` | 建置使用的相容程式碼 |
| `tools/` | configure、建置輔助程式及腳本 |
| `build/` | 產生的物件、函式庫與 `libmuesli` 別名 |

`build/` 是產生目錄。公開標頭檔位於 `include/`；`internal/` 中的私有實作標頭檔並非外部 API。

## 架構目標

configure 腳本可辨識 `arch/` 所代表的架構系列：x86_64、x32、i386、ARM、AArch64、LoongArch64、m68k、MIPS、MIPS64、MIPS n32、MicroBlaze、OpenRISC、PowerPC、PowerPC64、RISC-V 32/64、SuperH 與 S390X。端序及浮點 ABI 變體由目標編譯器與其旗標選定。

CI 執行階段矩陣涵蓋 x86_64、以 i486 指令下限建置的 i386 ABI、i586、i686、ARM 軟浮點、ARM 硬浮點、AArch64、MIPS 小端、PowerPC、PowerPC64 小端、RISC-V 64、S390X 與 m68k。其他可辨識目標可以交叉編譯，但目前不宣稱已由此矩陣進行執行階段驗證。

`i386` 編譯器目標不代表支援 i386 指令集下限：保留的 musl configure 邏輯會選擇 i486，因為實作使用 i386 不具備的原子操作。

## 建置產物

`make` 會產生 `build/libmuesli.a` 和 `build/libmuesli.so`，作為 musl 相容靜態、動態 libc 產物的別名。安裝產物保留標準 `libc.a`、`libc.so`、標頭檔及 `ld-musl-<arch>.so.1` 載入器路徑，供既有 musl 工具鏈與應用程式使用。
