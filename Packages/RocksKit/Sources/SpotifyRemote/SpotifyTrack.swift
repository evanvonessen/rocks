import Foundation

/// A search result used for playback on Spotify, never for artist preferences.
public struct SpotifyTrack: Decodable, Identifiable, Sendable {
  private struct Artist: Decodable, Sendable {
    let name: String
  }

  /// The Spotify identifier used to check that the active device still has this track.
  public let id: String
  /// The track title as displayed in Spotify.
  public let name: String
  /// Total playing time in milliseconds.
  public let duration: Int
  /// Whether the track needs Spotify’s explicit-content label.
  public let explicit: Bool
  private let artists: [Artist]
  private let isPlayable: Bool?

  private enum CodingKeys: String, CodingKey {
    case id, name, explicit, artists
    case duration = "duration_ms"
    case isPlayable = "is_playable"
  }

  var uri: String { "spotify:track:\(id)" }
  /// All credited performers in the order supplied by Spotify.
  public var credits: String { artists.map(\.name).joined(separator: ", ") }
  /// The public Spotify page for opening this recording outside the player.
  public var link: URL? { URL(string: "https://open.spotify.com/track/\(id)") }

  func matches(_ artist: String) -> Bool {
    isPlayable != false && duration > 0 && id.wholeMatch(of: /[a-zA-Z0-9]{22}/) != nil
      && artists.contains { $0.name.caseInsensitiveCompare(artist) == .orderedSame }
  }
}
