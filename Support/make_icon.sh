#!/bin/bash
# 生成 iOS 应用图标（只在 macOS 上跑，需要 sips）
set -e
cd "$(dirname "$0")"
SRC="appicon.png"
if [ ! -f "$SRC" ]; then
  echo "本机没有图标源图，从网络取一张"
  curl -fsSL "https://aka.doubaocdn.com/s/02JXzcW9o0" -o "$SRC"
fi
OUT="../Sources/Assets.xcassets/AppIcon.appiconset"
mkdir -p "$OUT"
for s in 40 58 60 80 87 120 180 1024; do
  sips -z "$s" "$s" "$SRC" --out "$OUT/icon-$s.png" >/dev/null
done
echo "图标已生成到 $OUT"
