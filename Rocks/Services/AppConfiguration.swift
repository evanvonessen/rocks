import Foundation
import RocksAPI

enum AppConfiguration {
  static var spotifyClientID: String? {
    #if DEBUG && targetEnvironment(simulator)
      let environment = ProcessInfo.processInfo.environment
      if environment["ROCKS_TEST_LIBRARY"] != nil {
        return environment["ROCKS_TEST_SPOTIFY"] == "1" ? String(repeating: "a", count: 32) : nil
      }
    #endif
    let value = Bundle.main.object(forInfoDictionaryKey: "SpotifyClientID") as? String
    guard let value, value.wholeMatch(of: /[a-zA-Z0-9]{32}/) != nil else { return nil }
    return value
  }

  static var service: ServiceOrigin? {
    #if DEBUG && targetEnvironment(simulator)
      let environment = ProcessInfo.processInfo.environment
      if environment["ROCKS_TEST_LIBRARY"] != nil {
        return environment["ROCKS_TEST_ORIGIN"].flatMap(ServiceOrigin.init)
      }
    #endif
    if let url = Bundle.main.object(forInfoDictionaryKey: "RocksOrigin") as? String, !url.isEmpty {
      return ServiceOrigin(url)
    }
    #if DEBUG && targetEnvironment(simulator)
      return ServiceOrigin("http://127.0.0.1:8765")
    #else
      return nil
    #endif
  }

  static func keychainAccount(for url: URL) -> String {
    #if DEBUG
      if let test = ProcessInfo.processInfo.environment["ROCKS_TEST_LIBRARY"] {
        return "test.\(test).\(url.absoluteString)"
      }
    #endif
    return "session.\(url.absoluteString)"
  }
}
