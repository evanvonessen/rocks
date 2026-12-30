import Foundation

extension SpotifyClient {
  private struct Following: Decodable {
    let artists: SpotifyPage<LibraryEntry>
  }

  private struct History: Decodable {
    let track: LibraryEntry?
  }

  /// Returns one shelf in Spotify’s order, without storing any of its contents.
  public func browse(_ collection: SpotifyCollection) async throws -> [SpotifyItem] {
    guard includesLibrary else { throw SpotifyError.denied }
    var query = [URLQueryItem(name: "limit", value: "20")]
    if collection == .artists { query.append(URLQueryItem(name: "type", value: "artist")) }
    let data = try await request(collection.path, query: query)
    let decoder = JSONDecoder()
    let entries: [LibraryEntry?]
    switch collection {
    case .artists:
      entries = try decoder.decode(Following.self, from: data).artists.items
    case .playlists:
      entries = try decoder.decode(SpotifyPage<LibraryEntry>.self, from: data).items
    case .tracks, .recent:
      entries = try decoder.decode(SpotifyPage<History>.self, from: data).items.map { $0?.track }
    }
    return entries.compactMap { entry in
      entry.flatMap { SpotifyItem(entry: $0, collection: collection) }
    }
  }
}
