import Foundation

/// A library entry that opens its canonical page in Spotify.
public struct SpotifyItem: Sendable {
  /// The title returned by Spotify, preserving the original capitalization.
  public let name: String
  /// Artist credits in Spotify order, omitted for entries without track metadata.
  public let detail: String?
  /// The public Spotify URL built from a validated item ID.
  public let url: URL
  /// Whether Spotify marked this entry as explicit.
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
