#!/bin/bash
set -euo pipefail

version=0.65.1
sha256=c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0
install=".cache/swiftlint-$version"

if [[ ! -x $install/swiftlint ]]; then
  mkdir -p .cache
  temp=$(mktemp -d .cache/lint.XXXXXXXX)
  trap 'rm -rf "$temp"' EXIT
  url="https://github.com/realm/SwiftLint/releases/download/$version/portable_swiftlint.zip"
  curl -fsSL --retry 3 "$url" -o "$temp/swiftlint.zip"
  echo "$sha256  $temp/swiftlint.zip" | shasum -a 256 -c - >&2
  unzip -q "$temp/swiftlint.zip" -d "$temp/bin"
  mv "$temp/bin" "$install"
fi
"$install/swiftlint" lint --no-cache --quiet --config .swiftlint.yml "$@"
