import Foundation
import Observation
import RocksCore

@MainActor
@Observable
final class ShowLibrary {
  private let guest: GuestLibrary
  private(set) var concerts: [Concert] = []
  private(set) var preferences: Preferences
  var notice: String?
  var selected: Concert?
  var choosingAreas = false

  init(guest: GuestLibrary = GuestLibrary()) {
    self.guest = guest
    preferences = guest.load()
    do {
      concerts = try guest.concerts()
    } catch {
      notice = "The concert calendar couldn’t be opened."
    }
  }

  var cities: [String] {
    Set(concerts.map(\.venue.city)).union(preferences.areas).sorted()
  }

  var local: [Concert] { concerts.filter(preferences.includes) }

  var saved: [Concert] { concerts.filter { preferences.savedShows.contains($0.id) } }

  var lineup: Lineup { .local(concerts, preferences: preferences) }

  func decide(_ artist: String, like: Bool?) {
    update { $0.decide(on: artist, like: like) }
  }

  func update(_ edit: (inout Preferences) -> Void) {
    var next = preferences
    edit(&next)
    do {
      try guest.save(next)
      preferences = next
    } catch {
      notice = "Your choices couldn’t be saved. Try again."
    }
  }

  func toggleSaved(_ show: Concert) {
    update {
      if !$0.savedShows.insert(show.id).inserted {
        $0.savedShows.remove(show.id)
      }
    }
  }
}
