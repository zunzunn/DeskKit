#!/bin/bash
set -eu
cd "$(dirname "$0")"
export CLANG_MODULE_CACHE_PATH="$PWD/.build/ModuleCache"
swift build --disable-sandbox
app=DeskKit.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
cp .build/debug/DeskKit "$app/MacOS/"
mkdir -p .build/DeskKit.iconset
swift Icon.swift
cp .build/DeskKit.icns "$app/Resources/"
cat > "$app/Info.plist" <<PLIST
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.deskkit.app</string>
<key>CFBundleName</key><string>DeskKit</string>
<key>CFBundleExecutable</key><string>DeskKit</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>DeskKit.icns</string>
<key>CFBundleVersion</key><string>1</string>
</dict></plist>
PLIST
codesign --force --sign - DeskKit.app
