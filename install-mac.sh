#!/usr/bin/env bash
# ============================================================
#  dong桌宠 · macOS 一键安装 / 部署脚本  v3
#  仓库：doudou-5/dong-pet-mac
#
#  v3 变化：不再只靠文件名猜架构。下载后直接读主程序的 Mach-O 头，
#          校验真实架构，装错会明确告诉你原因，而不是莫名闪退。
#
#  Mac「终端」里一行搞定（国内可用的 jsDelivr 通道）：
#    bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/doudou-5/dong-pet-mac@main/install-mac.sh)"
#
#  注：不要用 raw.githubusercontent.com，国内大概率超时。
# ============================================================
set -euo pipefail

REPO="${PET_REPO:-doudou-5/dong-pet-mac}"

APP_NAME="dong桌宠"
APP_PATH="/Applications/${APP_NAME}.app"
BRANCH="${PET_BRANCH:-main}"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/dongpet.XXXXXX")"
MOUNT="$TMP/mnt"

cleanup() {
  if [ -d "$MOUNT" ]; then hdiutil detach "$MOUNT" -quiet >/dev/null 2>&1 || true; fi
  rm -rf "$TMP"
}
trap cleanup EXIT INT TERM

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[1;32m✓ %s\033[0m\n' "$*"; }
warn() { printf '    \033[1;33m! %s\033[0m\n' "$*"; }
die()  { printf '\n\033[1;31m✗ %s\033[0m\n\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] && die "别用 sudo 运行这个脚本，普通用户直接跑就行。"

case "$(uname -m)" in
  arm64)  ARCH="arm64";  HINT="Apple 芯片（M1/M2/M3/M4）" ;;
  x86_64) ARCH="x64";    HINT="Intel 芯片" ;;
  *) die "认不出这台 Mac 的 CPU：$(uname -m)" ;;
esac
say "机型：$HINT → 需要 ${ARCH} 包"

# ------------------------------------------------------------
#  架构识别（不依赖 Xcode 命令行工具）
# ------------------------------------------------------------
read_arch() {
  local exe="$1" out bytes
  if command -v file >/dev/null 2>&1; then
    out="$(file -b "$exe" 2>/dev/null || true)"
    case "$out" in
      *universal*) printf 'universal'; return 0 ;;
      *arm64*)     printf 'arm64';     return 0 ;;
      *x86_64*)    printf 'x86_64';    return 0 ;;
    esac
  fi
  # 兜底：直接读 Mach-O 头的 cputype（偏移 4，小端 4 字节）
  bytes="$(od -An -tx1 -j4 -N4 "$exe" 2>/dev/null | tr -d ' \n' || true)"
  case "$bytes" in
    0c000001) printf 'arm64'  ;;
    07000001) printf 'x86_64' ;;
    *)        printf ''       ;;
  esac
}

verify_arch() {
  local app="$1" exe a
  [ "${PET_SKIP_ARCH_CHECK:-0}" = "1" ] && return 0

  exe="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist" 2>/dev/null || true)"
  [ -n "$exe" ] || exe="$(basename "$app" .app)"
  if [ ! -f "$app/Contents/MacOS/$exe" ]; then
    warn "找不到主程序，跳过架构校验"
    return 0
  fi

  a="$(read_arch "$app/Contents/MacOS/$exe")"
  case "$a" in
    universal) ok "通用二进制，两种芯片都能跑"; return 0 ;;
    "")        warn "读不出架构，跳过校验"; return 0 ;;
  esac

  if [ "$ARCH" = "arm64" ] && [ "$a" = "arm64" ]; then
    ok "架构匹配（arm64）"; return 0
  fi
  if [ "$ARCH" = "x64" ] && [ "$a" = "x86_64" ]; then
    ok "架构匹配（x86_64）"; return 0
  fi
  # Apple 芯片能靠 Rosetta 2 跑 Intel 版，允许继续；反过来的情况不可能跑
  if [ "$ARCH" = "arm64" ] && [ "$a" = "x86_64" ]; then
    warn "这个包是 Intel(x86_64) 版，会通过 Rosetta 2 转译运行"
    warn "能跑，但会慢一点、更费电；作者有空的话建议要原生 arm64 版"
    return 0
  fi
  die "装不了：这个包是 ${a} 的，你这台 Mac 是 ${ARCH}。
    请到 Release 页下载标着 ${ARCH} 的那个包，
    或者提醒作者补一个 ${ARCH} 版本的安装包。"
}

# ------------------------------------------------------------
app_in_dir() { find "$1" -type d -name '*.app' 2>/dev/null | head -n 1; }

sign_and_quarantine() {
  local app="$1" n=0 f
  say "清除隔离标记 + 临时签名（没买苹果开发者证书，这步必做）"
  xattr -dr com.apple.quarantine "$app" 2>/dev/null || true
  while IFS= read -r f; do
    if codesign --force --sign - "$f" >/dev/null 2>&1; then n=$((n + 1)); fi
  done < <(find "$app/Contents" -type f \( -perm -111 -o -name '*.dylib' \) 2>/dev/null || true)
  codesign --force --sign - "$app" >/dev/null 2>&1 || true
  ok "内部文件已签名 $n 个"
  if codesign --verify --strict "$app" >/dev/null 2>&1; then
    ok "签名校验通过"
  else
    warn "签名校验未通过（多半不影响启动，先跑起来看看）"
  fi
}

install_app_from() {
  local src="$1"
  [ -n "${src:-}" ] && [ -d "$src" ] || die "压缩包里没找到 .app"
  verify_arch "$src"          # 先验架构，验不过就不动 /Applications
  say "装进「应用程序」"
  rm -rf "$APP_PATH" 2>/dev/null || sudo rm -rf "$APP_PATH"
  if ! cp -R "$src" "$APP_PATH" 2>/dev/null; then sudo cp -R "$src" "$APP_PATH"; fi
  [ -d "$APP_PATH" ] || die "拷贝失败，检查 /Applications 的写入权限"
  ok "已安装：$APP_PATH"
  sign_and_quarantine "$APP_PATH"
}

install_from_dmg() {
  local dmg="$1" src
  say "挂载 dmg"
  hdiutil attach "$dmg" -nobrowse -quiet -mountpoint "$MOUNT" || die "打不开这个 dmg：$dmg"
  src="$(app_in_dir "$MOUNT")"
  install_app_from "$src"
  hdiutil detach "$MOUNT" -quiet >/dev/null 2>&1 || true
}

install_from_zip() {
  local zip="$1" src inner
  say "解压 zip"
  mkdir -p "$TMP/unz"
  ditto -xk "$zip" "$TMP/unz" || die "解压失败：$zip"
  src="$(app_in_dir "$TMP/unz")"
  if [ -n "$src" ]; then install_app_from "$src"; return; fi
  inner="$(find "$TMP/unz" -type f -name '*.dmg' 2>/dev/null | head -n 1)"
  [ -n "$inner" ] || die "这个 zip 里既没有 .app 也没有 .dmg"
  warn "zip 内层还有 dmg，继续挂载"
  install_from_dmg "$inner"
}

# ------------------------------------------------------------
#  找安装包：优先文件名带架构的；没有就退而取任意 dmg，靠 verify_arch 兜底
# ------------------------------------------------------------
URL=""
PKG_ARCH_NAMED=0

resolve_pkg() {
  local json u
  json="$(curl -fsSL --retry 3 --connect-timeout 20 \
        -H 'Accept: application/vnd.github+json' \
        "https://api.github.com/repos/${REPO}/releases?per_page=5" 2>/dev/null || true)"
  [ -n "$json" ] || return 1

  u="$(printf '%s' "$json" | tr ',' '\n' | grep -oE 'https://[^"]+\.dmg' | grep -i -- "$ARCH" | head -n 1)"
  if [ -n "$u" ]; then URL="$u"; PKG_ARCH_NAMED=1; return 0; fi

  u="$(printf '%s' "$json" | tr ',' '\n' | grep -oE 'https://[^"]+\.zip' | grep -i -- "$ARCH" | head -n 1)"
  if [ -n "$u" ]; then URL="$u"; PKG_ARCH_NAMED=1; return 0; fi

  u="$(printf '%s' "$json" | tr ',' '\n' | grep -oE 'https://[^"]+\.dmg' | head -n 1)"
  if [ -n "$u" ]; then URL="$u"; PKG_ARCH_NAMED=0; return 0; fi

  u="$(printf '%s' "$json" | tr ',' '\n' | grep -oE 'https://[^"]+\.zip' | head -n 1)"
  if [ -n "$u" ]; then URL="$u"; PKG_ARCH_NAMED=0; return 0; fi

  return 1
}

build_from_source() {
  say "Releases 里没有可用的安装包，改成从源码编译（第一次 5~15 分钟）"
  command -v npm >/dev/null 2>&1 || die "这台 Mac 还没装 Node.js。
    装好再重跑本脚本即可：
      · 官网 LTS：https://nodejs.org  （一路下一步）
      · 或者：brew install node@20
    （如果是 AI 在帮你装，把这段报错发给它。）"

  mkdir -p "$TMP/src"
  curl -fL --progress-bar --retry 3 --connect-timeout 20 \
    "https://codeload.github.com/${REPO}/tar.gz/refs/heads/${BRANCH}" \
    -o "$TMP/src.tar.gz" \
    || die "下载源码失败：检查仓库 ${REPO} 是否 Public、分支是否 ${BRANCH}"
  tar -xzf "$TMP/src.tar.gz" -C "$TMP/src" --strip-components=1 || die "解压源码失败"

  ( cd "$TMP/src" \
      && npm ci \
      && npx electron-forge make --config forge.config.mac.js --platform=darwin --arch="$ARCH" ) \
    || die "编译失败。把上面的报错整段发给作者。"

  local dmg zip
  dmg="$(find "$TMP/src/out/make" -name '*.dmg' 2>/dev/null | head -n 1)"
  if [ -n "$dmg" ]; then install_from_dmg "$dmg"; return; fi
  zip="$(find "$TMP/src/out/make" -name '*.zip' 2>/dev/null | head -n 1)"
  if [ -n "$zip" ]; then install_from_zip "$zip"; return; fi
  die "编译跑完了，但 out/make 里没有产物"
}

# ------------------------------------------------------------
if resolve_pkg; then
  if [ "$PKG_ARCH_NAMED" = "1" ]; then
    ok "找到匹配 ${ARCH} 的安装包"
  else
    warn "Release 里的包文件名没标架构，先下下来校验实际架构"
  fi
else
  warn "Releases 里没有任何 dmg / zip"
fi

if [ -n "$URL" ]; then
  say "下载安装包（约 100~150MB，慢的话耐心等）"
  if ! curl -fL --progress-bar --retry 3 --retry-delay 2 --connect-timeout 20 "$URL" -o "$TMP/pkg"; then
    warn "下载失败。可以手动打开这个链接下载："
    printf '      %s\n' "$URL"
    warn "下好后双击 dmg 把「%s」拖进「应用程序」，再执行：\n' "$APP_NAME"
    printf '      xattr -dr com.apple.quarantine "%s"\n' "$APP_PATH"
    die "脚本到此停止"
  fi
  case "${URL%%\?*}" in
    *.dmg) install_from_dmg "$TMP/pkg" ;;
    *.zip) install_from_zip "$TMP/pkg" ;;
    *)     die "不认识的安装包格式：${URL##*/}" ;;
  esac
else
  build_from_source
fi

# ------------------------------------------------------------
say "启动"
open "$APP_PATH" || die "启动失败，试试在「应用程序」里右键 → 打开"
sleep 4

printf '\n────────────────────────────────────────────\n'
if pgrep -f "$APP_NAME" >/dev/null 2>&1; then
  ok "进程还活着，安装完成 🎉"
  printf '\n  它就在你的桌面上，按住可以拖，单击会说话，右键有菜单。\n'
else
  warn "没检测到运行中的进程，可能被系统拦下了"
  printf '\n  打开「系统设置 → 隐私与安全性」，滚到底看有没有\n'
  printf '  「已阻止 %s，仍要打开」→ 点「仍要打开」。\n' "$APP_NAME"
  printf '  如果提示「已损坏」，执行下面这行后重开：\n\n'
  printf '    xattr -dr com.apple.quarantine "%s"\n' "$APP_PATH"
fi
printf '\n  右键菜单里的「陪我聊聊天」等互动，第一次会要键盘/辅助功能权限，\n'
printf '  允许后功能才完整（不给我们也能拖能点）。\n'
printf '\n  想彻底删掉：把「应用程序」里的 %s 拖进废纸篓即可。\n' "$APP_NAME"
printf '────────────────────────────────────────────\n\n'
