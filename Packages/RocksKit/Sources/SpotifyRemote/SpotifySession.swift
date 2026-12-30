import Foundation

/// A device-local authorization used exclusively for Spotify requests.
public struct SpotifySession: Codable, Sendable {
  let token: String
  let refreshToken: String
  let expires: Date
  let scopes: Set<String>

  /// Requires every optional read scope before exposing the library browser.
  public var includesLibrary: Bool {
    scopes.isSuperset(of: [
      "user-follow-read", "user-library-read", "playlist-read-private",
      "user-read-recently-played",
    ])
  }
}
