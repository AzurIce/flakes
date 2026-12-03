# Flake 模板

## Rust 开发环境（`#rust`）

从 notist 提取的开发环境，保留 Crane，通过 `craneLib.devShell` 创建开发 shell，不依赖 Cargo 项目结构，也不包含项目打包配置。

### 使用

在项目目录中初始化（模板推送到远端后可用）：

```sh
nix flake init -t github:AzurIce/flakes#rust
nix develop
```

也可以直接使用本地模板：

```sh
nix flake init -t "path:$HOME/flakes#rust"
nix develop
```

如果项目位于 Git 仓库中，进入开发环境前先运行 `git add flake.nix .envrc .gitignore`，让 Nix 能读取新增文件。首次运行 `nix develop` 后，再将生成的 `flake.lock` 加入 Git。模板只提供开发环境；新项目可在 `nix develop` 后运行 `cargo init`。

配置好 direnv 的 shell hook 后，运行 `direnv allow`，即可在进入项目目录时自动加载开发环境。`.envrc` 采用 [nix-direnv 官方的 source_url 写法](https://github.com/nix-community/nix-direnv#direnv-source_url)，使用 3.2.0 或更新版本，并在需要下载时校验 SHA-256。`.gitignore` 忽略 `.direnv/` 和 Cargo 的 `target/`，保留项目生成的 `flake.lock`。

### 环境内容

- Rust nightly `2026-12-01`，包含 Cargo、rust-src、rustfmt、clippy。
- `wasm32-unknown-unknown` target。
- cargo-edit、just、samply、wasm-bindgen-cli、miniserve。
- 支持 x86_64 Linux、aarch64 Linux、Apple Silicon macOS。

模板不附带 `flake.lock`；新项目首次运行 `nix develop` 时会解析依赖并生成自己的锁文件。修改 `flake.nix` 中的 nightly 日期、target 或工具列表即可定制；在项目目录运行 `nix flake update` 更新 Nix 依赖。选择更新的 nightly 日期前，也需要更新 rust-overlay。

## Jai 开发环境（`#jai`）

基于 [Jacket](https://github.com/matteopolak/jacket) 的 Jai 开发 shell，提供 `jacket` 命令本身、编译器 `jaic`（同一包内还安装了语言服务器 `jailsp` 和 linter `jailint`）、格式化工具 `jaifmt`，以及 `just`。

### 使用

```sh
nix flake init -t github:AzurIce/flakes#jai
nix develop
```

本地模板同样可用：

```sh
nix flake init -t "path:$HOME/flakes#jai"
nix develop
```

进入环境后可以直接编译运行单个文件：

```sh
jaic main.jai -interp   # 解释执行（不需要链接器）
jaic main.jai -exe main # 生成可执行文件
jaifmt main.jai         # 格式化
```

也可以用 `jacket` 管理项目：

```sh
jacket new hello
cd hello
jacket run
jacket test
```

`.envrc` 与 Rust 模板一致，使用 nix-direnv 3.2.0 的 `source_url` 写法；`.gitignore` 忽略 `.direnv/`、Jacket 的 `target/` 输出目录，以及未优化 macOS 构建产生的 `.build/`。

### 环境内容

- `jacket`、`jaic`、`jailsp`、`jailint`、`jaifmt`、`just`。
- 支持 x86_64 Linux、aarch64 Linux、Apple Silicon macOS。
- `jaic` 自带标准库，并已配置好 C 链接器；macOS 上会使用 Nix 提供的 `cc`。

Jacket 的 Nix 包从源码构建，首次 `nix develop` 需要编译 `jaic`、`jacket` 及其 LLVM 23 依赖，耗时较长；之后的项目会复用 Nix store 中的结果。模板固定使用 Jacket 自己锁定的 nixpkgs 来构建工具链（LLVM 23 和 nightly Rust 不一定存在于任意 nixpkgs 版本中），因此不要给 `jacket` 加 `inputs.nixpkgs.follows`。

上游 flake 只打包了 `jaic` 和 `jaifmt`，没有 `jacket` 命令本身。模板通过给上游 `jaic` 包追加 `cargoBuildFlags = [ "-p" "jacket" ]` 把它一起构建出来，所以 `packages.jacket`（也是 `packages.default`）和 devShell 中都会包含 `jacket`。Jacket 更新时不需要改这段配置。

模板不附带 `flake.lock`；首次运行 `nix develop` 时生成。在项目目录运行 `nix flake update jacket` 可以更新工具链版本。
