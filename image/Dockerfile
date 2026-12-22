# base 镜像 —— 最小可用的构建环境（rust · zig · 基础工具）
#
# 复原的依据：image/inputs.txt（版本 + URL + sha256）。
# 二进制（.deb）是 release 资产 ⇒ 由 fetch.sh 取来、校验后放进 pkgs/。
#
# 多架构：每个架构一份镜像、同一个 tag（manifest list）⇒ 开发机拉自己架构那份
#   （**别在 Apple Silicon 上拿 amd64 那份编**：qemu 模拟下 rustc 会崩/极慢）

FROM debian:12

ARG RUST_VERSION=1.100.1
ARG ZIG_VERSION=0.17.1
ARG TARGETARCH=amd64

# —— vendored 的构建必需品（从 release 资产来，已校验 sha256）——
COPY pkgs/*.deb /tmp/pkgs/
RUN dpkg -i /tmp/pkgs/*.deb || (apt-get update && apt-get install -f -y) \
 && rm -rf /tmp/pkgs

# —— rust（rustup 自带 dist 的 sha256 校验）——
RUN curl -fsSLo /tmp/rustup-init \
      https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu/rustup-init \
 && chmod +x /tmp/rustup-init \
 && /tmp/rustup-init -y --no-modify-path --default-toolchain "${RUST_VERSION}" \
 && rm -f /tmp/rustup-init

# —— zig（按 URL + sha256）——
RUN set -eux; cd /tmp \
 && case "$TARGETARCH" in \
      amd64) Z=zig-x86_64-linux-${ZIG_VERSION}.tar.xz;  ZSUM=3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a ;; \
      arm64) Z=zig-aarch64-linux-${ZIG_VERSION}.tar.zx;  ZSUM=a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795 ;; \
    esac \
 && curl -fsSLO "https://ziglang.org/download/${ZIG_VERSION}/$Z" \
 && echo "$ZSUM  $Z" | sha256sum -c - \
 && tar xf "$Z" && mv zig-*/ /usr/local/zig && ln -sf /usr/local/zig/zig /usr/local/bin/zig \
 && rm -f "$Z"

# —— 工具链清单（像 SBOM）——
RUN { \
      echo "rustc=$(rustc --version)"; \
      echo "cargo=$(cargo --version)"; \
      echo "zig=$(zig version)"; \
      echo "tar=$(tar --version | head -1)"; \
    } > /usr/local/share/base-toolchain.txt

WORKDIR /src
