import Foundation

/// A library entry that opens its canonical page in Spotify.
public struct SpotifyItem: Sendable {
  public let name: String
  public let detail: String?
  public let url: URL
  public let explicit: Bool

  init?(entry: LibraryEntry, collection: SpotifyCollection) {
    guard let id = entry.id, id.wholeMatch(of: /[A-Za-z0-9]{22}/) != nil,
      let url = URL(string: "https://open.spotify.com/\(collection.destination)/\(id)")
    else { return nil }
    self.url = url
    name = entry.name
    detail = entry.artists?.map(\.name).joined(separator: ", ")
    explicit = entry.explicit == true
  }
}
