#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

sources=(Rocks RocksUITests Packages/RocksKit/Sources Packages/RocksKit/Tests)
python3 scripts/boundaries.py
bash scripts/swiftlint.sh "${sources[@]}"
xcrun swift-format lint --configuration .swift-format --strict --recursive "${sources[@]}"
