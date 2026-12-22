# x-cmd-pkgbuild/base —— 构建用的 **base 镜像**（可复原）

> base = 最小可用的构建环境（rust · zig · 基础工具）。
> 全局镜像（再加 go · sqlite/duckdb 的头 · 验证工具）在 `goruzi/build`。

## 为什么单独一个仓

- **base 是共享资产** —— 不止 pkgbuild 的项目用它（sumimi 等也是）；
- **「可复原」要连 base 的输入一起钉** ⇒ 清单与 vendored 的资产得有个地方放。

## 复原的依据：输入清单

`image/inputs.txt` —— 每个工具：**版本 + 来源 URL + sha256**。
构建时逐个校验（`sha256sum -c`）⇒ 不符就失败，不静默继续。

**要 vendored 的二进制（.apk）不进仓** ⇒ 作为 **release 资产**（带 sha256）⇒
复原时从 release 取、校验、再装进镜像。

## 二进制只进 release 资产

仓里只有：Dockerfile、输入清单、构建脚本、.gitattributes。
**任何二进制都不进仓**（工具链 tarball 是 URL+sha256 现场下；.apk 是 release 资产）。

## 构建

```sh
docker buildx build --platform linux/amd64,linux/arm64 \
    -t ghcr.io/sumimi-dev/base:v1 image/
docker push ghcr.io/sumimi-dev/base:v1
```

⇒ 多架构：每个架构一份镜像、同一个 tag（manifest list）⇒ 开发机拉自己架构那份
（**别在 Apple Silicon 上拿 amd64 那份编**：qemu 模拟下 rustc 会崩/极慢）。

## 相关

- `goruzi/build` —— 共享构建库 + 全局镜像
- `goruzi/mneme` —— 设计 HQ（issue #2 全局镜像 · #3 可复现 build）
- `x-cmd-pkgbuild/mneme` —— pkg org 的规范与发版规则
