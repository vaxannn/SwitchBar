#!/bin/bash
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

echo "🔨 Building SwitchBar..."
swift build -c release

APP_BUNDLE="SwitchBar.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp .build/release/SwitchBar "$APP_BUNDLE/Contents/MacOS/SwitchBar"
cp Resources/AppIcon.icns "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

cat << 'EOF' > "$APP_BUNDLE/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>SwitchBar</string>
    <key>CFBundleIdentifier</key>
    <string>com.vaxan.SwitchBar</string>
    <key>CFBundleName</key>
    <string>SwitchBar</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1.0</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>NSAppleEventsUsageDescription</key>
    <string>SwitchBar requires access to toggle system settings.</string>
    <key>NSBluetoothAlwaysUsageDescription</key>
    <string>SwitchBar requires Bluetooth access to connect to AirPods.</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_BUNDLE"

echo "📂 Installing to /Applications..."
rm -rf "/Applications/$APP_BUNDLE"
cp -R "$APP_BUNDLE" "/Applications/$APP_BUNDLE"
codesign --force --deep --sign - "/Applications/$APP_BUNDLE" 2>/dev/null || true

echo "✅ SwitchBar.app built and installed to /Applications successfully!"
