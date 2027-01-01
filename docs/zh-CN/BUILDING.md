# 构建与安装

Muesli 沿用 musl 的 `configure` 和 GNU Make 构建流程。请在类 POSIX 系统上准备 C 编译器、binutils、GNU Make 和 shell。

## 本机构建

建议配置独立安装前缀，并将动态加载器安装在同一前缀下：

```sh
./configure \
  --prefix="$HOME/opt/muesli" \
  --syslibdir="$HOME/opt/muesli/lib"
make -j"$(getconf _NPROCESSORS_ONLN)"
make install
```

构建会在源码树的 `build/libmuesli.a` 和 `build/libmuesli.so` 生成静态、动态库别名。`make install` 会在配置的前缀下安装 libc 兼容库名、头文件、加载器链接和 musl 编译器封装。打包时可设置 `DESTDIR`：

```sh
make DESTDIR="$PWD/stage" install
```

`configure` 会生成 `config.mak`，这是不应提交的构建状态文件。可运行 `./configure --help` 查看配置选项。

## 交叉编译

先安装目标平台的编译器和 binutils，再指定相符的目标三元组与工具前缀。例如：

```sh
CC=aarch64-linux-gnu-gcc \
AR=aarch64-linux-gnu-ar \
RANLIB=aarch64-linux-gnu-ranlib \
./configure --target=aarch64-linux-gnu \
  --prefix=/opt/muesli/aarch64 --syslibdir=/lib
make -j4
```

编译器、归档器、ranlib、目标三元组、端序和浮点 ABI 必须一致。`arm`（软浮点）与 `armhf`（硬浮点）属于不同 ABI，不能混用二者的程序或库。

musl 的 i386 移植要求至少使用 i486 指令集。因此本项目以 `-march=i486` 构建和测试 i386 ABI；i586 与 i686 分别使用对应的 CPU 选项。

## Windows 主机

使用 MSYS2 UCRT GCC 工具链时，必须从 MSYS2 UCRT64 的 Bash 或 zsh 终端运行 configure 和 make。PowerShell 与命令提示符不包含该工具链所需的 MSYS2 环境和依赖。此构建方式不代表 Muesli 是原生 Windows 目标 libc。

## 运行时使用

Muesli 程序需要确保 configure 时选择的目标加载器路径指向 Muesli 的 `libc.so`。架构和 ABI 相符的现有 musl 动态程序也可以使用该路径。替换系统 libc 前请先阅读[兼容性说明](COMPATIBILITY.md)。
