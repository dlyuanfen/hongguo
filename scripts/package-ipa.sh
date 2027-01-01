#!/bin/sh
# 把编好的 Hongguo.app 打成无签名 hongguo.ipa 并自检
# （bundle/版本/显示名/图标/协议 JS，任一不对就地报错）。
# 用法：./scripts/package-ipa.sh [app 路径] [输出路径]
set -eu
cd "$(dirname "$0")/.."

APP="${1:-build/xcodebuild-ipa/Build/Products/Release-iphoneos/Hongguo.app}"
OUT="${2:-build/hongguo.ipa}"

[ -d "$APP" ] || { echo "app not found: $APP" >&2; exit 1; }
[ -f "$APP/Hongguo" ] || { echo "app binary missing in $APP" >&2; exit 1; }

if command -v plutil >/dev/null 2>&1; then
  [ "$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")" = "com.dlyuanfen.hongguo" ] \
    || { echo "bundle id mismatch" >&2; plutil -p "$APP/Info.plist" >&2; exit 1; }
  [ "$(plutil -extract CFBundleShortVersionString raw "$APP/Info.plist")" = "1.3.3" ] \
    || { echo "version mismatch (expected 1.3.3)" >&2; exit 1; }
  [ "$(plutil -extract CFBundleVersion raw "$APP/Info.plist")" = "16" ] \
    || { echo "build mismatch (expected 16)" >&2; exit 1; }
  [ "$(plutil -extract CFBundleDisplayName raw "$APP/Info.plist")" = "红果" ] \
    || { echo "display name mismatch" >&2; exit 1; }
  echo "Info.plist OK: com.dlyuanfen.hongguo 1.3.3 (16) 红果"
fi
[ -f "$APP/Assets.car" ] || { echo "Assets.car missing (icon/brand assets)" >&2; exit 1; }
for js in BufferRuntime PureSign PlayerSignV5 UpstreamVideoTab; do
  [ -f "$APP/HongguoJS/$js.js" ] || { echo "HongguoJS/$js.js missing from app" >&2; exit 1; }
done
[ -f "$APP/Licenses/GPL-3.0.txt" ] || { echo "Licenses/GPL-3.0.txt missing" >&2; exit 1; }
echo "Assets + HongguoJS + Licenses OK"

rm -rf build/ipa-staging
mkdir -p build/ipa-staging/Payload "$(dirname "$OUT")"
cp -R "$APP" build/ipa-staging/Payload/
rm -f "$OUT"
( cd build/ipa-staging && zip -qr -X "../$(basename "$OUT")" Payload )
if [ "$(dirname "$OUT")" != "build" ]; then
  cp "build/$(basename "$OUT")" "$OUT"
fi
echo "packaged: $OUT"
ls -lh "$OUT"
