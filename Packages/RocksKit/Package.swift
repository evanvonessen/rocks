// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "RocksKit",
  platforms: [.iOS(.v18), .macOS(.v15)],
  products: [
    .library(name: "RocksCore", targets: ["RocksCore"]),
    .library(name: "RocksAPI", targets: ["RocksAPI"]),
    .library(name: "SpotifyRemote", targets: ["SpotifyRemote"]),
  ],
  targets: [
    .target(name: "RocksCore"),
    .target(name: "Transport"),
    .target(name: "RocksAPI", dependencies: ["RocksCore", "Transport"]),
    .target(name: "SpotifyRemote", dependencies: ["Transport"]),
    .testTarget(name: "RocksKitTests", dependencies: ["RocksCore", "RocksAPI", "SpotifyRemote"]),
  ]
)
