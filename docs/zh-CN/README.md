# Muesli libc

Muesli libc 是一个基于 musl libc 的 libc 项目。Muesli（麦片）由颗粒分明的谷物组成，也可以自由搭配；这幅画面体现了项目的方向：让 libc 由边界清晰、可组合的部分构成。

项目保留 musl 的 configure/Make 构建系统和大部分架构源码布局。私有实现模块按职责直接组织在 `internal/` 下；公共头文件仍位于 `include/`，架构专用代码仍位于 `arch/`。

## 文档

- [构建与安装](BUILDING.md)
- [源码布局与架构目标](ARCHITECTURE.md)
- [运行时与 musl 应用兼容性](COMPATIBILITY.md)
- [开发与 CI](DEVELOPMENT.md)
- [安全策略与上游公告](SECURITY.md)

## 许可

Muesli 采用 MIT 许可。上游 musl 许可、归属信息和第三方声明保存在根目录的 [NOTICE](../../NOTICE)。
