# Muesli libc

[English](README.md) | [简体中文](README_zh-CN.md) | [繁體中文](README_zh-TW.md) | [日本語](README_ja-JP.md)

Muesli libc 是一个基于 musl libc 的 libc 项目。Muesli（麦片）由颗粒分明的谷物组成，也可以自由搭配；这幅画面正是项目的设计理念：让 libc 由边界清晰、可组合的部分构成。

源码按 libc 的职责和各架构实现组织。Muesli 以 musl 精简、重视标准的基础为起点，探索如何按不同系统的需要选择并组合 libc 组件。当前构建流程仍沿用这份 musl 衍生源码树提供的方式；“可组合”是项目的设计方向，并不表示现阶段每个组件都已提供独立选择或打包接口。

## 构建

构建前提与安装细节见 [INSTALL](INSTALL)。基本构建流程如下：

```sh
./configure --prefix="$HOME/opt/muesli"
make
make install
```

configure 脚本支持用于交叉编译的编译器和目标选项。可以通过 `./configure --help` 查看选项，并在构建前选择适合目标平台的工具链。

## 许可与致谢

Muesli libc 采用 MIT 许可，详见 [LICENSE](LICENSE)。本项目基于 musl libc，谨向 musl 的开发者和贡献者致谢。[NOTICE](NOTICE) 保留了 musl 原有的许可与归属信息，包括第三方组件的相关声明。
