# 开发与 CI

在将选定私有代码整理进职责清晰的 `internal/` 模块时，继续保持 musl 构建系统和架构路径可用。不要将私有头文件暴露为公共 API；修改 vendored 或上游文件前，应先检查其许可声明并记录相关决策。

## 本地构建

使用 `./configure` 生成 `config.mak`，再通过 GNU Make 构建。修改 C 代码时，先用预期的目标工具链编译，再运行针对性测试。libc 和应用程序的架构选项必须一致。

`tests/compat/` 中的源码组成黑盒测试。运行脚本为 `scripts/tests/run-musl-compat.sh`，需要通过 `TARGET_*` 环境变量提供目标编译器、归档器、ranlib、QEMU 用户态程序和目标三元组。脚本会下载并验证上游 musl 1.2.6 作为固定 ABI 对照基线，构建两种 libc，并通过暂存的 Muesli 加载器运行 musl 编译的程序。GitHub Actions 会为架构矩阵提供这些变量。

## CI 与发布

`.github/workflows/ci.yml` 在 Ubuntu 26.04 上构建静态和动态库，在架构矩阵中运行 ABI 测试，并为每个目标上传暂存包。MIPS 小端矩阵项使用 Ubuntu 24.04，以提供所需的交叉编译器。GitHub Actions 依赖使用精确版本标签，不使用提交哈希。当前 `VERSION` 为 `0.1.0-dev`；`v<VERSION>` 格式的标签会在所有矩阵任务通过后发布这些包及 SHA-256 清单，带连字符的版本会发布为 GitHub 预发布版。`.github/workflows/codeql.yml` 执行 C/C++ 静态分析；Dependabot 每周检查 GitHub Actions 引用。

矩阵使用 QEMU 用户态执行；除 MIPS 小端在 Ubuntu 24.04 上运行外，其余目标均使用 Ubuntu 26.04。任务通过表示该目标的测试程序实际运行成功；这不代表矩阵之外的架构或真实硬件也已验证。

## 变更与声明

架构和 ABI 变更应保持局部。支持范围或 CI 覆盖改变时，同步更新多语言架构与兼容文档。架构、构建工具链及外部依赖决策记录在根目录 [DECISIONS.md](../../DECISIONS.md)。保留上游版权和许可声明，详见 [NOTICE](../../NOTICE)。
