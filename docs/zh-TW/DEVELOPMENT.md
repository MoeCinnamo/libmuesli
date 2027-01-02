# 開發與 CI

將選定私有程式碼整理至職責清楚的 `internal/` 模組時，仍須保持 musl 建置系統與架構路徑可用。不要將私有標頭檔暴露為公開 API；修改 vendored 或上游檔案前，應先檢查授權聲明並記錄相關決策。

## 本機建置

使用 `./configure` 產生 `config.mak`，再透過 GNU Make 建置。修改 C 程式碼時，先使用預期的目標工具鏈編譯，再執行針對性測試。libc 與應用程式的架構選項必須一致。

私有實作與標頭檔依職責放在 `internal/<module>/` 中。白箱測試放在所屬套件的 `internal/<module>/tests/` 下，並使用 `*.test.c` 檔名；黑箱測試依模組放在根目錄 `tests/<module>/` 下。

`tests/compat/` 中的原始碼構成黑箱測試。執行腳本為 `scripts/tests/run-musl-compat.sh`，需要透過 `TARGET_*` 環境變數提供目標編譯器、歸檔器、ranlib、QEMU 使用者模式程式及目標三元組。腳本會下載並驗證上游 musl 1.2.6 作為固定 ABI 對照基線、建置兩種 libc，並透過暫存的 Muesli 載入器執行 musl 編譯的程式。相容性測試程式與探針會停用編譯器預設的堆疊保護，避免工具鏈加固額外引入無關的 `__stack_chk_fail_local` 連結相依性。GitHub Actions 會為架構矩陣提供這些變數。

## CI 與發行

`.github/workflows/ci.yml` 會在提取要求、推送至 `master` 及手動觸發時執行。它會在架構矩陣建置靜態與動態函式庫、執行 ABI 測試、為每個目標上傳暫存套件，再將整合後的架構套件與 `SHA256SUMS` 作為工作流程產物上傳，保留 14 天。MIPS 小端矩陣項目使用 Ubuntu 24.04，以提供所需的交叉編譯器。GitHub Actions 相依項目使用明確的完整版本標籤，不使用提交雜湊。推送 tag 不會觸發 CI。手動觸發時必須輸入與 `v<VERSION>` 相符且已存在的 GitHub Release 標籤；所有矩陣工作通過後，工作流程會將整合套件與校驗清單上傳至該 Release，不會建立 GitHub Release。Dependabot 每週檢查 GitHub Actions 引用。

矩陣使用 QEMU 使用者模式；除 MIPS 小端在 Ubuntu 24.04 上執行外，其餘目標均使用 Ubuntu 26.04。另有獨立的 x86_64 工作使用 GCC 建置上游 musl 參照版本，並以 Clang 21 原始碼覆蓋率插樁建置 Muesli。僅供覆蓋率使用的 Muesli 建置會連結相符的 compiler-rt 21 profile runtime、執行相同的 musl ABI 黑盒測試，再透過 `llvm-profdata-21` 和 `llvm-cov-21` 產生 HTML 與 LCOV 報告。相容性測試腳本會使用上游 musl wrapper 編譯僅供覆蓋率工作使用的 PIC 適配物件，將 compiler-rt 的 glibc fortify 格式化呼叫轉送至 Muesli 的 `vfprintf` 和 `vsnprintf`；此物件不會進入一般架構建置。報告會作為獨立工作流程產物上傳並保留 14 天，不包含在架構套件或 GitHub Release 資產中。手動執行時需填寫既有 Release 的版本標籤及是否為預發行版；目前開發版預設選擇預發行。上傳成功後，工作流程會將所選狀態套用至該 Release，但不會建立 Release。工作通過表示該目標的測試程式確實執行成功；不代表矩陣以外的架構或實體硬體也已驗證。

## 變更與聲明

架構與 ABI 變更應保持局部。支援範圍或 CI 涵蓋內容變更時，請同步更新多語言架構與相容性文件。架構、建置工具鏈及外部相依決策記錄於根目錄 [DECISIONS.md](../../DECISIONS.md)。請保留上游版權與授權聲明，詳見 [NOTICE](../../NOTICE)。
