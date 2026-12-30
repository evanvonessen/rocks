#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

bash scripts/style.sh
python3 scripts/iphone_test.py
swift test --package-path Packages/RocksKit -Xswiftc -warnings-as-errors

xcodebuild build -project Rocks.xcodeproj -scheme Rocks -configuration Release \
  -sdk iphoneos -destination "generic/platform=iOS" -derivedDataPath "$PWD/.build/Device" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO -quiet
app=.build/Device/Build/Products/Release-iphoneos/Rocks.app
plutil -lint "$app/PrivacyInfo.xcprivacy"
test -x "$app/Rocks"
if LC_ALL=C grep -aq 'ROCKS_TEST_' "$app/Rocks"; then
  echo 'The device build includes simulator test settings.' >&2
  exit 1
fi

device=${SIMULATOR_ID:-$(xcrun simctl list devices available -j | python3 scripts/iphone.py)}
xcodebuild test -project Rocks.xcodeproj -scheme Rocks \
  -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$PWD/.build/DerivedData" \
  -parallel-testing-enabled NO
