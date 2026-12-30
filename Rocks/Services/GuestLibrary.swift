import Foundation
import RocksCore

struct GuestLibrary {
  private let defaults: UserDefaults
  private let key = "guest.preferences"

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  func load() -> Preferences {
    guard let data = defaults.data(forKey: key) else { return Preferences() }
    return (try? JSONDecoder().decode(Preferences.self, from: data)) ?? Preferences()
  }

  func save(_ preferences: Preferences) throws {
    defaults.set(try JSONEncoder().encode(preferences), forKey: key)
  }

  func concerts() throws -> [Concert] {
    guard let file = Bundle.main.url(forResource: "Schedule", withExtension: "json") else {
      throw CocoaError(.fileNoSuchFile)
    }
    return try Schedule.decode(Data(contentsOf: file))
  }
}
