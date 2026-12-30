import Foundation
import Observation
import RocksAPI
import RocksCore

@MainActor
@Observable
final class ShowLibrary {
  private let guest: GuestLibrary
  private var account: AccountStore?
  private var version: Int?
  private var personal: Lineup?
  private(set) var concerts: [Concert] = []
  private(set) var preferences: Preferences
  private(set) var saving = false
  var notice: String?
  var selected: Concert?
  var choosingAreas = false
  var choosingArtists = false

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
  var lineup: Lineup { personal ?? .local(concerts, preferences: preferences) }

  func connect(_ account: AccountStore) async {
    self.account = account
    selected = nil
    choosingArtists = false
    choosingAreas = false
    version = nil
    personal = nil
    preferences = account.session == nil ? guest.load() : Preferences()
    await refresh()
  }

  func refresh() async {
    guard let account, let client = account.client, !saving else { return }
    guard let session = account.session else {
      if let calendar = try? await client.concerts(), !Task.isCancelled, account.session == nil {
        concerts = calendar
      }
      return
    }
    saving = true
    defer { saving = false }
    do {
      let feed = try await client.feed(session)
      if account.session?.token == session.token { apply(feed) }
    } catch {
      if !Task.isCancelled { report(error, for: session) }
    }
  }

  func decide(_ artist: String, like: Bool?) {
    update { $0.decide(on: artist, like: like) }
  }

  func toggleSaved(_ show: Concert) {
    update {
      if !$0.savedShows.insert(show.id).inserted {
        $0.savedShows.remove(show.id)
      }
    }
  }

  func update(_ edit: (inout Preferences) -> Void) {
    guard !saving else { return }
    var next = preferences
    edit(&next)
    if let session = account?.session {
      save(next, for: session)
      return
    }
    do {
      try guest.save(next)
      preferences = next
    } catch {
      notice = "Your choices couldn’t be saved. Try again."
    }
  }

  private func save(_ next: Preferences, for session: RocksSession) {
    guard let version, let client = account?.client else {
      notice = "Pull down on For You to reconnect before changing your choices."
      return
    }
    let before = preferences
    let priorLineup = personal
    preferences = next
    personal = nil
    saving = true
    Task {
      defer { saving = false }
      do {
        let feed = try await client.update(next, version: version, session: session)
        if account?.session?.token == session.token { apply(feed) }
      } catch {
        guard account?.session?.token == session.token else { return }
        preferences = before
        personal = priorLineup
        report(error, for: session)
      }
    }
  }

  private func apply(_ feed: Feed) {
    preferences = feed.preferences
    version = feed.version
    concerts = feed.concerts
    personal = feed.lineup
  }

  private func report(_ error: Error, for session: RocksSession) {
    guard account?.session?.token == session.token else { return }
    if let rejection = error as? ServiceError {
      if rejection.status == 401 { account?.forget() }
      notice = rejection.errorDescription
    } else {
      notice = "Couldn’t sync with Rocks. Pull down on For You to retry."
    }
  }
}
