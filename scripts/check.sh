#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

bash scripts/style.sh
swift test --package-path Packages/RocksKit

device=${SIMULATOR_ID:-$(xcrun simctl list devices available -j | python3 scripts/iphone.py)}
xcodebuild test -project Rocks.xcodeproj -scheme Rocks \
  -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$PWD/.build/DerivedData" \
  -parallel-testing-enabled NO -quiet
