# 源码布局与架构

Muesli 保留 musl 的 configure、Make 构建系统和架构目录布局。私有实现模块按职责直接组织在 `internal/` 下。

## 主要目录

| 路径 | 职责 |
| --- | --- |
| `internal/<module>/` | 按职责组织的 libc 实现模块和分配器源码 |
| `internal/core/` | libc 全局状态和版本数据 |
| `internal/compat/` | 按架构选择的兼容实现 |
| `internal/crt/` | 安装供工具链使用的启动对象源码 |
| `internal/ldso/api/` | 动态链接器的 libc 入口实现 |
| `internal/ldso/runtime/` | 动态链接器运行时实现 |
| `internal/include/` | 仅供构建使用的转发头文件 |
| `internal/scan/` | stdio 与 stdlib 共用的整数和浮点扫描器 |
| `internal/sync/` | 原子操作、futex 和锁实现 |
| `internal/syscall/` | 原始系统调用接口及结果处理 |
| `arch/<arch>/` | 系统调用、ABI、类型、汇编和架构配置 |
| `arch/generic/` | 与架构无关的底层定义 |
| `include/` | 安装供外部使用的 libc 公共头文件 |
| `tools/` | configure、构建辅助程序和脚本 |
| `build/` | 生成的对象、库和 `libmuesli` 别名 |

`build/` 是生成目录。`internal/` 根目录不放实现文件；私有头文件与所属包源码放在一起，跨包引用显式写出包路径。白盒 C 测试放在 `internal/<module>/tests/` 下，文件名使用 `*.test.c`；黑盒测试放在 `tests/<module>/` 下。公共头文件位于 `include/`；`internal/` 中的私有实现不是外部 API。架构 ABI 定义和架构专用源码路径仍位于 `arch/`。

## 架构目标

configure 脚本识别 `arch/` 中对应的架构系列：x86_64、x32、32 位 x86（i486 及以上）、ARM、AArch64、LoongArch64、m68k、MIPS、MIPS64、MIPS n32、MicroBlaze、OpenRISC、PowerPC、PowerPC64、RISC-V 32/64、SuperH 和 S390X。端序及浮点 ABI 变体由目标编译器和编译选项决定。保留的 `arch/i386/` 目录表示 musl 的 32 位 x86 ABI 实现，不代表支持 80386 指令基线。

CI 运行时矩阵覆盖 x86_64、分别以 i486、i586 和 i686 指令基线构建的 32 位 x86、ARM 软浮点、ARM 硬浮点、AArch64、MIPS 小端、PowerPC、PowerPC64 小端、RISC-V 64、S390X 和 m68k。x86 任务使用各自的 `-march` 值，并在构建前验证编译器实际采用的基线。其他已识别目标可以交叉编译，但目前不宣称它们已由此矩阵进行运行时验证。

## 构建产物

`make` 会生成 `build/libmuesli.a` 和 `build/libmuesli.so`，作为 musl 兼容静态、动态 libc 产物的别名。安装产物保留标准的 `libc.a`、`libc.so`、头文件和 `ld-musl-<arch>.so.1` 加载器路径，供现有 musl 工具链与应用使用。
