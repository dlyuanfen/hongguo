#!/bin/sh
# 生成 HongguoPlugin.xcodeproj（macOS 上跑）。
# 需要 XcodeGen：没装就用 Homebrew 装；装不上就报错，别静默跳过。
set -eu
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "xcodegen not found, installing via brew..."
    brew install xcodegen
  else
    echo "xcodegen is required but not installed, and brew is not available." >&2
    echo "Install it first: brew install xcodegen" >&2
    exit 1
  fi
fi

# 校验平级目录，别等 xcodebuild 才报错。
for d in ../Hongguo ../Gnoix; do
  [ -d "$d" ] || { echo "missing checkout (expected beside this repo): $d" >&2; exit 1; }
done
[ -d ../Hongguo/Sources ] || { echo "../Hongguo doesn't look like the hongguo-ios checkout" >&2; exit 1; }
[ -d ../Gnoix/PluginKit ] || { echo "../Gnoix/PluginKit not found" >&2; exit 1; }

# 协议签名 JS 不进仓库，生成工程前从平级 Hongguo checkout
# 拷进 Resources/HongguoJS（folder 引用进 framework）。
mkdir -p Resources/HongguoJS
for js in BufferRuntime PureSign PlayerSignV5 UpstreamVideoTab; do
  cp "../Hongguo/Sources/Networking/$js.js" "Resources/HongguoJS/$js.js"
done

# 新图标（橙底白色播放键，牛哥选定方案3）覆盖上游 AppIcon/BrandLogo/distribution。
# 图标以 base64 文本存仓库（快照推送不支持二进制），构建时解码。
ICON_SRC="Resources/AppIcon"
ICON_SET="../Hongguo/Resources/Assets.xcassets/AppIcon.appiconset"
tr -d '\n' < "$ICON_SRC/AppIcon.png.b64" | openssl base64 -d -A -out "$ICON_SET/AppIcon.png"
cp "$ICON_SET/AppIcon.png" "$ICON_SET/AppIcon-Dark.png"
cp "$ICON_SET/AppIcon.png" "$ICON_SET/AppIcon-Tinted.png"
tr -d '\n' < "$ICON_SRC/BrandLogo.png.b64" | openssl base64 -d -A -out "../Hongguo/Resources/Assets.xcassets/BrandLogo.imageset/BrandLogo.png"
[ -d ../Hongguo/distribution ] && cp "$ICON_SET/AppIcon.png" ../Hongguo/distribution/icon.png || true
echo "custom icon applied"

xcodegen generate --spec project.yml
echo "generated: HongguoPlugin.xcodeproj"

# xcodegen 会按 project.yml 的 info.properties 重写 Resources/Info.plist；
# 如果 properties 里漏了 Gnoix 键，这里就地报错（imusic 教训）。
if command -v plutil >/dev/null 2>&1; then
  for key in GnoixPluginID GnoixPluginName GnoixPluginEntryClass GnoixPluginAPIVersion; do
    val="$(plutil -extract "$key" raw Resources/Info.plist 2>/dev/null || true)"
    [ -n "$val" ] || { echo "generated Info.plist missing $key — check project.yml info.properties" >&2; exit 1; }
  done
  echo "generated Info.plist OK: GnoixPluginID=$(plutil -extract GnoixPluginID raw Resources/Info.plist)"
fi
