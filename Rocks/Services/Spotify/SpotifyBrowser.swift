import Foundation
import Observation
import SpotifyRemote

@MainActor
@Observable
final class SpotifyBrowser {
  let collections = SpotifyCollection.allCases
  var selection = SpotifyCollection.artists
  private(set) var items: [SpotifyItem] = []
  private(set) var loading = false
  private(set) var error: String?

  func clear() {
    items = []
    error = nil
  }

  func load(through spotify: SpotifyStore) async {
    clear()
    guard let client = spotify.client, spotify.libraryAllowed else { return }
    let source = selection
    loading = true
    defer { if source == selection { loading = false } }
    do {
      let page = try await client.browse(source)
      guard !Task.isCancelled, source == selection, spotify.client === client else { return }
      items = page
    } catch {
      guard !Task.isCancelled, source == selection, spotify.client === client else { return }
      if error as? SpotifyError == .expired { spotify.report(error) }
      self.error = (error as? SpotifyError)?.errorDescription ?? "Couldn’t open your library."
    }
  }
}
