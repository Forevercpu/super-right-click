#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_ROOT="$PROJECT_ROOT/build"
DERIVED_DATA="$BUILD_ROOT/DerivedData"
PRODUCTS_DIRECTORY="$DERIVED_DATA/Build/Products/Release"
APP_PATH="$PRODUCTS_DIRECTORY/SuperRightClick.app"
EXTENSION_PATH="$APP_PATH/Contents/PlugIns/SuperRightClickFinder.appex"
STAGING_DIRECTORY="$BUILD_ROOT/dmg"
DMG_PATH="$BUILD_ROOT/SuperRightClick-AppleSilicon.dmg"

cd "$PROJECT_ROOT"

rm -rf "$BUILD_ROOT"
mkdir -p "$BUILD_ROOT"

xcodegen generate

xcodebuild \
  -project SuperRightClick.xcodeproj \
  -scheme SuperRightClick \
  -configuration Release \
  -derivedDataPath "$DERIVED_DATA" \
  -destination "platform=macOS,arch=arm64" \
  CODE_SIGNING_ALLOWED=NO \
  build

test -d "$APP_PATH"
test -d "$EXTENSION_PATH"

codesign \
  --force \
  --sign - \
  --entitlements "$PROJECT_ROOT/SuperRightClickFinder/SuperRightClickFinder.entitlements" \
  "$EXTENSION_PATH"

codesign \
  --force \
  --sign - \
  --entitlements "$PROJECT_ROOT/SuperRightClick/SuperRightClick.entitlements" \
  "$APP_PATH"

codesign --verify --deep --strict --verbose=2 "$APP_PATH"

mkdir -p "$STAGING_DIRECTORY"
ditto "$APP_PATH" "$STAGING_DIRECTORY/SuperRightClick.app"
ln -s /Applications "$STAGING_DIRECTORY/Applications"
cp "$PROJECT_ROOT/INSTALL.md" "$STAGING_DIRECTORY/安装说明.md"

hdiutil create \
  -volname "超级右键" \
  -srcfolder "$STAGING_DIRECTORY" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "$DMG_PATH"

