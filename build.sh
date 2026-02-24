#!/bin/bash
set -e

APP_NAME="DiskVisual"
BUILD_DIR="/Users/dongxg/SourceCode/DiskVisual"
APP_BUNDLE="$BUILD_DIR/build/$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Parse arguments: ./build.sh [release|debug]
CONFIG="${1:-release}"
if [ "$CONFIG" = "release" ]; then
    SWIFT_CONFIG="release"
    echo "Building RELEASE..."
else
    SWIFT_CONFIG="debug"
    echo "Building DEBUG..."
fi

# Clean previous build
rm -rf "$APP_BUNDLE"

# Build
cd "$BUILD_DIR"
swift build -c "$SWIFT_CONFIG" 2>&1 | tail -5

# Create .app bundle structure
echo "Creating app bundle..."
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy binary
cp ".build/$SWIFT_CONFIG/$APP_NAME" "$MACOS/$APP_NAME"

# Strip debug symbols for release
if [ "$CONFIG" = "release" ]; then
    strip "$MACOS/$APP_NAME" 2>/dev/null || true
fi

# Create Info.plist
cat > "$CONTENTS/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>DiskVisual</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.diskvisual.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>DiskVisual</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
</dict>
</plist>
PLIST

# Generate icns from PNG icons
ICONSET="$BUILD_DIR/build/AppIcon.iconset"
mkdir -p "$ICONSET"
ICON_SRC="$BUILD_DIR/DiskVisual/Assets.xcassets/AppIcon.appiconset"
cp "$ICON_SRC/icon_16x16.png" "$ICONSET/icon_16x16.png"
cp "$ICON_SRC/icon_16x16@2x.png" "$ICONSET/icon_16x16@2x.png"
cp "$ICON_SRC/icon_32x32.png" "$ICONSET/icon_32x32.png"
cp "$ICON_SRC/icon_32x32@2x.png" "$ICONSET/icon_32x32@2x.png"
cp "$ICON_SRC/icon_128x128.png" "$ICONSET/icon_128x128.png"
cp "$ICON_SRC/icon_128x128@2x.png" "$ICONSET/icon_128x128@2x.png"
cp "$ICON_SRC/icon_256x256.png" "$ICONSET/icon_256x256.png"
cp "$ICON_SRC/icon_256x256@2x.png" "$ICONSET/icon_256x256@2x.png"
cp "$ICON_SRC/icon_512x512.png" "$ICONSET/icon_512x512.png"
cp "$ICON_SRC/icon_512x512@2x.png" "$ICONSET/icon_512x512@2x.png"
iconutil -c icns "$ICONSET" -o "$RESOURCES/AppIcon.icns" 2>&1 || echo "iconutil not available, skipping icns"
rm -rf "$ICONSET"

echo ""
echo "Done! App bundle created at:"
echo "  $APP_BUNDLE"
echo ""
echo "Run with:"
echo "  open $APP_BUNDLE"
