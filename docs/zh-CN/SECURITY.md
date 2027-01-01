# 安全

漏洞报告和协调披露政策以根目录 [SECURITY.md](../../SECURITY.md) 为准。请勿在公开 issue 或 pull request 中披露疑似漏洞。

项目 `VERSION` 当前为 0.1.0-dev。CI 使用上游 musl 1.2.6 作为固定 ABI 对照基线，与 Muesli 项目版本相互独立。截至 2027 年 1 月 1 日，[musl 上游发布记录](https://musl.libc.org/releases.html)列出了影响 musl 1.2.6 的安全公告，涉及 `if_nameindex`/`getifaddrs`、`regcomp`、32 位 `qsort` 以及 GB18030 `iconv` 解码器。本仓库尚未独立确认 Muesli 是否包含所有相关修复。部署前请核对上游公告及所用 Muesli 的具体修订。

CI 兼容测试仅使用 musl 1.2.6 验证 ABI 行为。构建或测试通过不等于安全认证。保留传统 DES crypt 仅为兼容用途，不得用于新密码存储。
