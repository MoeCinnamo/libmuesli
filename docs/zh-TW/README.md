# Muesli libc

Muesli libc 是一個以 musl libc 為基礎的 libc 專案。Muesli（麥片）由顆粒分明的穀物組成，也可以自由搭配；這幅畫面體現了專案方向：讓 libc 由界線清楚、可組合的部分構成。

專案保留 musl 的 configure/Make 建置系統及大部分架構原始碼配置。私有實作模組依職責直接組織於 `internal/` 下；公開標頭檔仍位於 `include/`，架構專用程式碼仍位於 `arch/`。

## 文件

- [建置與安裝](BUILDING.md)
- [原始碼配置與架構目標](ARCHITECTURE.md)
- [執行階段與 musl 應用程式相容性](COMPATIBILITY.md)
- [開發與 CI](DEVELOPMENT.md)
- [安全政策與上游公告](SECURITY.md)

## 授權

Muesli 採用 MIT 授權。上游 musl 授權、歸屬資訊及第三方聲明保留於根目錄的 [NOTICE](../../NOTICE)。
