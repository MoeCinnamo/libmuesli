# 執行階段相容性

Muesli 衍生自 musl，並保留其 libc 介面、架構配置及 musl 相容的動態載入器命名。相容性必須依目標架構與 ABI 驗證；僅編譯成功不足以證明執行階段相容。

## 既有 musl 應用程式

CI 會下載並驗證上游 musl 1.2.6，將其作為固定的 ABI 對照基線；此版本獨立於 Muesli 專案的 `VERSION`。CI 使用相應版本的 `musl-gcc` 建置動態應用程式與共享物件，再暫存 Muesli 的標準載入器路徑，並在 QEMU 下透過該 Muesli 載入器啟動應用程式。

測試涵蓋 libc 記憶體配置與檔案 I/O、時間、errno、pthread 建立與執行緒區域儲存、`dlopen`/`dlsym`，以及傳統 DES `crypt` 結果。目前工作流程會在 x86_64、分別採用 i486、i586 與 i686 指令基線的 32 位元 x86、ARM、ARM 硬浮點、AArch64、MIPS 小端、PowerPC、PowerPC64 小端、RISC-V 64、S390X 與 m68k 執行此測試。
MIPS 小端工作使用 Ubuntu 24.04；其他架構工作使用 Ubuntu 26.04。

這是具代表性的 ABI 涵蓋範圍，不保證所有 musl 程式、架構變體、核心或選用擴充功能都相容。程式及其函式庫必須符合相同架構、端序、浮點 ABI 與指令基線。使用 glibc 私有介面或非標準假設的程式不在相容承諾範圍內。

靜態 musl 應用程式已將 libc 實作包含於可執行檔，無法透過替換載入器或共享函式庫改用 Muesli。CI 的相容性聲明僅針對動態連結應用程式。

## DES 行為

傳統雙字元鹽值的 DES 行為仍屬於相容範圍。CI 會檢查 `crypt("password", "ab")` 回傳 `abJnggxhB/yWI`。保留 DES crypt 僅為相容舊程式，不適合保護新密碼。

## 證據範圍

QEMU 使用者模式執行用於驗證使用者空間 ABI 與載入器行為，不能取代真實硬體或不同 Linux 核心上的測試。另請參閱[安全說明](SECURITY.md)；相容 CI 通過不代表已完成安全稽核。
