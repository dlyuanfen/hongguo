#!/bin/sh
# 校验一个 .gnoixplugin：manifest 与 Info.plist 一致、framework 是 arm64
# 真机库、入口符号存在、协议 JS 与资产目录齐全。
# macOS 上用 plutil / lipo / nm；Linux 上只做 zip + JSON 结构检查。
set -eu
PLUGIN="${1:-build/hongguo.gnoixplugin}"
[ -f "$PLUGIN" ] || { echo "not found: $PLUGIN" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM
unzip -q "$PLUGIN" -d "$TMP"

# 1. manifest.json
python3 - "$TMP/manifest.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
need = {"id": "hongguo", "name": "红果", "apiVersion": 1,
        "entryClass": "HongguoPluginEntry",
        "binaryPath": "HongguoPlugin.framework/HongguoPlugin"}
for k, v in need.items():
    assert m.get(k) == v, f"manifest {k}: expected {v!r}, got {m.get(k)!r}"
assert m.get("version") == "1.3.3", f"manifest version: expected 1.3.3, got {m.get('version')!r}"
assert m.get("updateURL") == "https://raw.githubusercontent.com/dlyuanfen/hongguo/main/update.json", \
    f"manifest updateURL mismatch: {m.get('updateURL')!r}"
print("manifest.json OK:", m["id"], m["version"])
PY

# 2. Info.plist 与 manifest 一致（macOS 才有 plutil；Linux 跳过此步）
if command -v plutil >/dev/null 2>&1; then
  PLIST="$TMP/HongguoPlugin.framework/Info.plist"
  [ -f "$PLIST" ] || { echo "Info.plist missing" >&2; exit 1; }
  for key in GnoixPluginID GnoixPluginName GnoixPluginEntryClass; do
    echo "  $key = $(plutil -extract "$key" raw "$PLIST")"
  done
  [ "$(plutil -extract GnoixPluginAPIVersion raw "$PLIST")" = "1" ] || { echo "apiVersion mismatch" >&2; exit 1; }
  [ "$(plutil -extract GnoixPluginID raw "$PLIST")" = "hongguo" ] || { echo "plugin id mismatch" >&2; exit 1; }
  [ "$(plutil -extract CFBundleIdentifier raw "$PLIST")" = "com.hongguo.gnoix.plugin.hongguo" ] || { echo "bundle id mismatch" >&2; exit 1; }
  [ "$(plutil -extract CFBundleShortVersionString raw "$PLIST")" = "1.3.3" ] || { echo "version mismatch" >&2; exit 1; }
  [ "$(plutil -extract CFBundleVersion raw "$PLIST")" = "16" ] || { echo "build mismatch (expected 16)" >&2; exit 1; }
  echo "Info.plist OK"
else
  echo "plutil not found (not macOS) — skipped Info.plist check"
fi

# 3. 二进制是 arm64 Mach-O 且含入口符号（macOS 才有 lipo/nm；Linux 跳过）
BIN="$TMP/HongguoPlugin.framework/HongguoPlugin"
[ -f "$BIN" ] || { echo "binary missing: $BIN" >&2; exit 1; }
if command -v lipo >/dev/null 2>&1; then
  lipo -info "$BIN" | grep -q "arm64" || { echo "binary is not arm64" >&2; exit 1; }
  echo "binary arch OK: $(lipo -info "$BIN")"
fi
if command -v nm >/dev/null 2>&1; then
  nm -gU "$BIN" 2>/dev/null | grep -q "HongguoPluginEntry" || \
    strings "$BIN" | grep -q "HongguoPluginEntry" || \
    { echo "entry symbol HongguoPluginEntry not found" >&2; exit 1; }
  echo "entry symbol OK"
fi

# 4. 协议签名 JS 必须在 framework 的 HongguoJS 文件夹里（缺了登录/播放
#    签名全挂；folder 引用漏写时这里 hard-fail，别靠人工核对）
for js in BufferRuntime PureSign PlayerSignV5 UpstreamVideoTab; do
  [ -f "$TMP/HongguoPlugin.framework/HongguoJS/$js.js" ] || { echo "HongguoJS/$js.js missing from framework" >&2; exit 1; }
done
echo "HongguoJS OK: 4 JS"

# 5. 资产目录（BrandLogo 等）与 GPL 许可随包
[ -f "$TMP/HongguoPlugin.framework/Assets.car" ] || { echo "Assets.car missing from framework" >&2; exit 1; }
[ -f "$TMP/HongguoPlugin.framework/Licenses/GPL-3.0.txt" ] || { echo "Licenses/GPL-3.0.txt missing from framework" >&2; exit 1; }
echo "Assets + Licenses OK"

echo "OK: $PLUGIN"

# 1.3.3 图标修正构建
