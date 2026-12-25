#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

echo "==> Generating Xcode project..."
xcodegen generate --spec project.yml

echo ""
echo "==> Building Battery Widget..."
xcodebuild \
    -project BatteryWidget.xcodeproj \
    -scheme BatteryWidget \
    -configuration Release \
    -derivedDataPath build \
    CODE_SIGN_IDENTITY="Apple Development" \
    DEVELOPMENT_TEAM=GTSBZ9SCZ2 \
    CODE_SIGN_STYLE=Automatic \
    build 2>&1 | tail -20

APP_PATH=$(find build/Build/Products/Release -name "Battery Widget.app" -maxdepth 1 2>/dev/null | head -1)

if [ -z "$APP_PATH" ]; then
    echo "ERROR: Build failed — .app not found"
    exit 1
fi

echo ""
echo "==> Build succeeded!"
echo "    App: $APP_PATH"
echo ""

# Copy to project root for easy access
cp -R "$APP_PATH" "./Battery Widget.app"
echo "==> Copied to: $(pwd)/Battery Widget.app"
echo ""
echo "To install:  open \"./Battery Widget.app\""
echo "Then right-click your desktop → Edit Widgets → search Battery"
