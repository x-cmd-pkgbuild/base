#!/bin/sh
# 取 **release 资产**里 vendored 的 deb（仓里没有二进制）⇒ 放进 pkgs/。
#
# 用法：image/fetch.sh <版本> <输出目录>
#   例：image/fetch.sh v1 pkgs
set -eu

VER="${1:?usage: fetch.sh <版本> <输出目录>}"
OUT="${2:?usage: fetch.sh <版本> <输出目录>}"
REPO="${BASE_REPO:-x-cmd-pkgbuild/base}"

mkdir -p "$OUT"
cd "$OUT"

# 从 release 取资产（清单在 image/inputs.txt；sha256 在那里面逐个对）
gh release download "$VER" --repo "$REPO" --pattern "pkgs/*.deb" --dir . || true

# 逐个校验（清单里记的 sha256）
if [ -f ../image/inputs.txt ]; then
    grep -E '^deb ' ../image/inputs.txt | while read -r _ name sha; do
        [ -f "$name" ] || { echo "缺资产：$name"; exit 1; }
        echo "$sha  $name" | sha256sum -c -
    done
fi
