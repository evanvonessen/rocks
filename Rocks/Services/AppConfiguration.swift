import Foundation
import RocksAPI

enum AppConfiguration {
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
