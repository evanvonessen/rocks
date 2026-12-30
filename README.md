# Rocks

Find live shows, discover artists and make plans with friends on iPhone.

## Development

Open `Rocks.xcodeproj` with Xcode 26.6 or later. Select the Rocks scheme and an
iPhone simulator with iOS 18 or later. Simulator builds require no signing team.

Run `bash scripts/check.sh` from the repository root. The first run downloads the
pinned SwiftLint release and verifies its checksum. Set `SIMULATOR_ID` to pick a
specific simulator. The same command runs on each pull request.

For the module map and change guidelines, see [Architecture](ARCHITECTURE.md).
