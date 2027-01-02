# 开发与 CI

在将选定私有代码整理进职责清晰的 `internal/` 模块时，继续保持 musl 构建系统和架构路径可用。不要将私有头文件暴露为公共 API；修改 vendored 或上游文件前，应先检查其许可声明并记录相关决策。

## 本地构建

使用 `./configure` 生成 `config.mak`，再通过 GNU Make 构建。修改 C 代码时，先用预期的目标工具链编译，再运行针对性测试。libc 和应用程序的架构选项必须一致。

私有实现与头文件按职责放在 `internal/<module>/` 中。白盒测试放在所属包的 `internal/<module>/tests/` 下，并使用 `*.test.c` 文件名；黑盒测试按模块放在根目录 `tests/<module>/` 下。

`tests/compat/` 中的源码组成黑盒测试。运行脚本为 `scripts/tests/run-musl-compat.sh`，需要通过 `TARGET_*` 环境变量提供目标编译器、归档器、ranlib、QEMU 用户态程序和目标三元组。脚本会下载并验证上游 musl 1.2.6 作为固定 ABI 对照基线，构建两种 libc，并通过暂存的 Muesli 加载器运行 musl 编译的程序。兼容测试程序和探针会禁用编译器默认的栈保护，避免测试工具链加固引入无关的 `__stack_chk_fail_local` 链接依赖。GitHub Actions 会为架构矩阵提供这些变量。

## CI 与发布

`.github/workflows/ci.yml` 会在拉取请求、推送到 `master` 以及手动触发时运行。它在架构矩阵中构建静态和动态库、运行 ABI 测试，为每个目标上传暂存包，随后将整合后的架构包和 `SHA256SUMS` 作为工作流产物上传，保留 14 天。MIPS 小端矩阵项使用 Ubuntu 24.04，以提供所需的交叉编译器。GitHub Actions 依赖使用精确版本标签，不使用提交哈希。推送 tag 不会触发 CI。手动触发时必须输入与 `v<VERSION>` 一致且已存在的 GitHub Release 标签；所有矩阵任务通过后，工作流会把整合包和校验清单上传到该 Release，不会创建 GitHub Release。Dependabot 每周检查 GitHub Actions 引用。

矩阵使用 QEMU 用户态执行；除 MIPS 小端在 Ubuntu 24.04 上运行外，其余目标均使用 Ubuntu 26.04。另有独立的 x86_64 任务使用 GCC 构建上游 musl 参照版本，并以 Clang 21 源代码覆盖率插桩构建 Muesli。仅用于覆盖率的 Muesli 构建会链接匹配的 compiler-rt 21 profile runtime、运行相同的 musl ABI 黑盒测试，再通过 `llvm-profdata-21` 和 `llvm-cov-21` 生成 HTML 与 LCOV 报告。兼容测试脚本会使用上游 musl wrapper 编译一个仅用于覆盖率任务的 PIC 适配对象，将 compiler-rt 的 glibc fortify 格式化调用转发到 Muesli 的 `vfprintf` 和 `vsnprintf`；该对象不会进入普通架构构建。报告作为独立工作流产物上传并保留 14 天，不包含在架构包或 GitHub Release 资产中。手动运行时需填写已有 Release 的版本标签及是否为预发布版本；当前开发版默认选择预发布。上传成功后，工作流会将所选状态应用到该 Release，但不会创建 Release。任务通过表示该目标的测试程序实际运行成功；这不代表矩阵之外的架构或真实硬件也已验证。

## 变更与声明

架构和 ABI 变更应保持局部。支持范围或 CI 覆盖改变时，同步更新多语言架构与兼容文档。架构、构建工具链及外部依赖决策记录在根目录 [DECISIONS.md](../../DECISIONS.md)。保留上游版权和许可声明，详见 [NOTICE](../../NOTICE)。
