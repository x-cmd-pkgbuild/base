#!/bin/sh
# 构建并推送 base 镜像（多架构）。
#
# 用法：image/build.sh <tag>
#   例：image/build.sh v1
#
# **可复原**：输入全部钉死（image/inputs.txt）⇒ 同输入 ⇒ 同 digest
#   （层时间戳靠 buildx 的 rewrite-timestamp；构建器版本要钉）
set -eu

TAG="${1:?usage: build.sh <tag>}"
HERE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO="${BASE_REPO:-ghcr.io/sumimi-dev/base}"

# vendored 的包从 release 取（仓里没有二进制）
sh "$HERE/fetch.sh" "$TAG" "$HERE/pkgs" || true

# --provenance=false：provenance 的签名带时间戳 ⇒ 会让 digest 变
docker buildx build \
    --platform linux/amd64,linux/arm64 \
    --provenance=false \
    --output "type=image,name=$REPO:$TAG,push=true" \
    "$HERE"
