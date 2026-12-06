#!/usr/bin/env bash
# 在 macOS 上一键打包 dong桌宠（无电量面板版）
# 用法：把整个 dongpet-mac 文件夹放到 Mac 上，双击运行本脚本，或在终端里执行 bash build-mac.sh
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v node >/dev/null 2>&1; then
  echo "没有检测到 Node.js。请先到 https://nodejs.org 下载 LTS 版并安装（一路默认下一步即可），然后重新运行本脚本。"
  exit 1
fi

ARCH="$(uname -m)"
case "$ARCH" in
  arm64) ARCH=arm64 ;;
  x86_64) ARCH=x64 ;;
  *) echo "未知架构：$ARCH"; exit 1 ;;
esac

echo "== 1/3 安装依赖（第一次会下载 Electron，约 1~5 分钟）"
npm ci

echo "== 2/3 编译并打包 macOS 应用（架构：$ARCH）"
npx electron-forge make --config forge.config.mac.js --platform=darwin --arch="$ARCH"

echo "== 3/3 收集产物到 dist/"
mkdir -p dist
find out/make -name '*.dmg' -exec cp {} dist/ \;
find out/make -name '*.zip' -exec cp {} dist/ \;
echo
echo "完成！产物在这里：$(pwd)/dist"
ls -lh dist
echo
echo "把 dist 里的 .dmg 或 .zip 发给朋友即可。"
