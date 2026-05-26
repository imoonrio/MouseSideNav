#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

swift build -c release

APP_DIR=".build/release/MouseSideNav.app"
MACOS_DIR="$APP_DIR/Contents/MacOS"
RESOURCES_DIR="$APP_DIR/Contents/Resources"

rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp ".build/release/MouseSideNav" "$MACOS_DIR/MouseSideNav"
cp "Sources/MouseSideNav/Resources/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
cp "Sources/MouseSideNav/Resources/MenuBarIcon.pdf" "$RESOURCES_DIR/MenuBarIcon.pdf"
cp "Sources/MouseSideNav/Resources/MenuBarIcon.png" "$RESOURCES_DIR/MenuBarIcon.png"
cp "Sources/MouseSideNav/Resources/MenuBarIcon@2x.png" "$RESOURCES_DIR/MenuBarIcon@2x.png"

cat > "$APP_DIR/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>MouseSideNav</string>
    <key>CFBundleIdentifier</key>
    <string>local.imoon.MouseSideNav</string>
    <key>CFBundleName</key>
    <string>鼠标侧键导航</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright (c) 2026 imoon</string>
</dict>
</plist>
PLIST

echo "Built $APP_DIR"
