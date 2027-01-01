# 原始碼配置與架構

Muesli 保留 musl 的 configure、Make 建置系統及架構目錄配置。私有實作模組依職責直接組織於 `internal/` 下。

## 主要目錄

| 路徑 | 職責 |
| --- | --- |
| `internal/<module>/` | 依職責組織的 libc 實作模組與配置器原始碼 |
| `internal/compat/` | 依架構選用的相容實作 |
| `internal/crt/` | 安裝供工具鏈使用的啟動物件原始碼 |
| `internal/ldso/api/` | 動態連結器的 libc 入口實作 |
| `internal/ldso/runtime/` | 動態連結器執行階段實作 |
| `internal/include/` | 建置期間使用的 libc 私有標頭檔 |
| `internal/` | 共用私有標頭檔與核心實作檔案 |
| `arch/<arch>/` | 系統呼叫、ABI、型別、組合語言及架構設定 |
| `arch/generic/` | 與架構無關的底層定義 |
| `include/` | 安裝供外部使用的 libc 公開標頭檔 |
| `tools/` | configure、建置輔助程式及腳本 |
| `build/` | 產生的物件、函式庫與 `libmuesli` 別名 |

`build/` 是產生目錄。公開標頭檔位於 `include/`；`internal/` 中的私有實作並非外部 API。架構 ABI 定義與架構專用原始碼路徑仍位於 `arch/`。

## 架構目標

configure 腳本可辨識 `arch/` 所代表的架構系列：x86_64、x32、32 位元 x86（i486 及更新版本）、ARM、AArch64、LoongArch64、m68k、MIPS、MIPS64、MIPS n32、MicroBlaze、OpenRISC、PowerPC、PowerPC64、RISC-V 32/64、SuperH 與 S390X。端序及浮點 ABI 變體由目標編譯器與其旗標選定。保留的 `arch/i386/` 目錄表示 musl 的 32 位元 x86 ABI 實作，不代表支援 80386 指令基線。

CI 執行階段矩陣涵蓋 x86_64、分別以 i486、i586 與 i686 指令基線建置的 32 位元 x86、ARM 軟浮點、ARM 硬浮點、AArch64、MIPS 小端、PowerPC、PowerPC64 小端、RISC-V 64、S390X 與 m68k。x86 工作會使用各自的 `-march` 值，並在建置前驗證編譯器實際採用的基線。其他可辨識目標可以交叉編譯，但目前不宣稱已由此矩陣進行執行階段驗證。

## 建置產物

`make` 會產生 `build/libmuesli.a` 和 `build/libmuesli.so`，作為 musl 相容靜態、動態 libc 產物的別名。安裝產物保留標準 `libc.a`、`libc.so`、標頭檔及 `ld-musl-<arch>.so.1` 載入器路徑，供既有 musl 工具鏈與應用程式使用。
