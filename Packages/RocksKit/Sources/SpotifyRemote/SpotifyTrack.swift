import Foundation

/// A search result used for playback on Spotify, never for artist preferences.
public struct SpotifyTrack: Decodable, Identifiable, Sendable {
  private struct Artist: Decodable, Sendable {
    let name: String
  }

  public let id: String
  public let name: String
  public let duration: Int
  public let explicit: Bool
  private let artists: [Artist]
  private let isPlayable: Bool?

  private enum CodingKeys: String, CodingKey {
    case id, name, explicit, artists
    case duration = "duration_ms"
    case isPlayable = "is_playable"
  }

  var uri: String { "spotify:track:\(id)" }
  public var credits: String { artists.map(\.name).joined(separator: ", ") }
  public var link: URL? { URL(string: "https://open.spotify.com/track/\(id)") }

  func matches(_ artist: String) -> Bool {
    isPlayable != false && duration > 0 && id.wholeMatch(of: /[a-zA-Z0-9]{22}/) != nil
      && artists.contains { $0.name.caseInsensitiveCompare(artist) == .orderedSame }
  }
}
