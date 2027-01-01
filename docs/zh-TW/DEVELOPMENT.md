# 開發與 CI

將選定私有程式碼整理至職責清楚的 `internal/` 模組時，仍須保持 musl 建置系統與架構路徑可用。不要將私有標頭檔暴露為公開 API；修改 vendored 或上游檔案前，應先檢查授權聲明並記錄相關決策。

## 本機建置

使用 `./configure` 產生 `config.mak`，再透過 GNU Make 建置。修改 C 程式碼時，先使用預期的目標工具鏈編譯，再執行針對性測試。libc 與應用程式的架構選項必須一致。

`tests/compat/` 中的原始碼構成黑箱測試。執行腳本為 `scripts/tests/run-musl-compat.sh`，需要透過 `TARGET_*` 環境變數提供目標編譯器、歸檔器、ranlib、QEMU 使用者模式程式及目標三元組。腳本會下載並驗證上游 musl 1.2.6 作為固定 ABI 對照基線、建置兩種 libc，並透過暫存的 Muesli 載入器執行 musl 編譯的程式。GitHub Actions 會為架構矩陣提供這些變數。

## CI 與發行

`.github/workflows/ci.yml` 在 Ubuntu 26.04 上建置靜態與動態函式庫，在架構矩陣執行 ABI 測試，並為每個目標上傳暫存套件。MIPS 小端矩陣項目使用 Ubuntu 24.04，以提供所需的交叉編譯器。GitHub Actions 相依項目使用明確的完整版本標籤，不使用提交雜湊。目前的 `VERSION` 為 `0.1.0-dev`；`v<VERSION>` 格式的標籤會在所有矩陣工作通過後發行這些套件及 SHA-256 清單，含連字號的版本會發行為 GitHub 預先發行版。`.github/workflows/codeql.yml` 執行 C/C++ 靜態分析；Dependabot 每週檢查 GitHub Actions 引用。

矩陣使用 QEMU 使用者模式；除 MIPS 小端在 Ubuntu 24.04 上執行外，其餘目標均使用 Ubuntu 26.04。工作通過表示該目標的測試程式確實執行成功；不代表矩陣以外的架構或實體硬體也已驗證。

## 變更與聲明

架構與 ABI 變更應保持局部。支援範圍或 CI 涵蓋內容變更時，請同步更新多語言架構與相容性文件。架構、建置工具鏈及外部相依決策記錄於根目錄 [DECISIONS.md](../../DECISIONS.md)。請保留上游版權與授權聲明，詳見 [NOTICE](../../NOTICE)。
