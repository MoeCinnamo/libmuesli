# 安全

漏洞通報及協調揭露政策以根目錄 [SECURITY.md](../../SECURITY.md) 為準。請勿在公開 issue 或 pull request 中揭露疑似漏洞。

專案 `VERSION` 目前為 0.1.0-dev。CI 使用上游 musl 1.2.6 作為固定 ABI 對照基線，與 Muesli 專案版本相互獨立。截至 2027 年 1 月 1 日，[musl 上游發行記錄](https://musl.libc.org/releases.html)列有影響 musl 1.2.6 的安全公告，涉及 `if_nameindex`/`getifaddrs`、`regcomp`、32 位元 `qsort` 及 GB18030 `iconv` 解碼器。本儲存庫尚未獨立確認 Muesli 是否包含所有相關修正。部署前請核對上游公告及所用 Muesli 的確切修訂。

CI 相容性測試僅使用 musl 1.2.6 驗證 ABI 行為。建置或測試通過不等於安全認證。保留傳統 DES crypt 僅為相容用途，不得用於新密碼儲存。
