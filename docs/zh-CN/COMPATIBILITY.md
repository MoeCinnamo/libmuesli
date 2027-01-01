# 运行时兼容性

Muesli 源自 musl，并保留其 libc 接口、架构布局及 musl 兼容的动态加载器命名。兼容性必须按目标架构和 ABI 验证；仅编译成功不足以证明运行时兼容。

## 现有 musl 应用

CI 会下载并验证上游 musl 1.2.6，将其作为固定的 ABI 对照基线；该版本独立于 Muesli 项目的 `VERSION`。CI 使用对应版本的 `musl-gcc` 构建动态应用和共享对象，再暂存 Muesli 的标准加载器路径，并在 QEMU 下通过该 Muesli 加载器启动应用。

测试覆盖 libc 内存分配和文件 I/O、时间、errno、pthread 创建与线程局部存储、`dlopen`/`dlsym`，以及传统 DES `crypt` 结果。当前工作流在 x86_64、分别采用 i486、i586 和 i686 指令基线的 32 位 x86、ARM、ARM 硬浮点、AArch64、MIPS 小端、PowerPC、PowerPC64 小端、RISC-V 64、S390X 和 m68k 上运行该测试。
MIPS 小端任务使用 Ubuntu 24.04；其余架构任务使用 Ubuntu 26.04。

这是具有代表性的 ABI 覆盖，不保证所有 musl 程序、架构变体、内核或可选扩展都兼容。程序及其库必须匹配架构、端序、浮点 ABI 和指令基线。依赖 glibc 私有接口或非标准假设的程序不在兼容承诺范围内。

静态 musl 应用已将 libc 实现包含在可执行文件中，无法通过替换加载器或共享库改用 Muesli。CI 的兼容声明仅针对动态链接应用。

## DES 行为

传统双字符盐值的 DES 行为仍属于兼容范围。CI 检查 `crypt("password", "ab")` 返回 `abJnggxhB/yWI`。保留 DES crypt 仅为兼容旧程序，不适合保护新密码。

## 证据范围

QEMU 用户态执行用于验证用户空间 ABI 与加载器行为，不能取代真实硬件或不同 Linux 内核上的测试。另请阅读[安全说明](SECURITY.md)；兼容 CI 通过不代表完成安全审计。
