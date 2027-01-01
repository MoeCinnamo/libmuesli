# Muesli libc

[English](README.md) | [简体中文](README_zh-CN.md) | [繁體中文](README_zh-TW.md) | [日本語](README_ja-JP.md)

Muesli libc 是一個以 musl libc 為基礎的 libc 專案。Muesli（麥片）由顆粒分明的穀物組成，也可以自由搭配；這幅畫面正是專案的設計理念：讓 libc 由界線清楚、可組合的部分構成。

原始碼依 libc 的職責與各架構實作來組織。Muesli 以 musl 精簡、重視標準的基礎為起點，探索如何依不同系統的需求選擇並組合 libc 元件。目前的建置流程仍沿用這份 musl 衍生原始碼樹提供的方式；「可組合」是專案的設計方向，並不表示現階段每個元件都已提供獨立選擇或封裝介面。

## 建置

建置需求與安裝細節請參閱 [INSTALL](INSTALL)。基本建置流程如下：

```sh
./configure --prefix="$HOME/opt/muesli"
make
make install
```

configure 腳本支援交叉編譯所需的編譯器與目標選項。可執行 `./configure --help` 查看選項，並在建置前選擇適合目標平台的工具鏈。

## 授權與致謝

Muesli libc 採用 MIT 授權，詳見 [LICENSE](LICENSE)。本專案以 musl libc 為基礎，謹向 musl 的開發者與貢獻者致謝。[NOTICE](NOTICE) 保留 musl 原有的授權與歸屬資訊，包括第三方元件的相關聲明。
