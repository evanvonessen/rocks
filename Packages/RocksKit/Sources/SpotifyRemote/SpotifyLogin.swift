import CryptoKit
import Foundation

/// A single authorization attempt whose verifier stays in memory until the callback arrives.
public struct SpotifyLogin: Sendable {
  /// The app-specific scheme shared with the registered redirect URI.
  public static let callbackScheme = "com.evanvonessen.rocks.spotify"
  /// The authorization URL to open in the browser for this attempt.
  public let url: URL
  let verifier: String
  let clientID: String
  let state: String
  static let redirect = "\(callbackScheme)://callback"

  /// Creates fresh state and proof-key material for a single browser session.
  public init(clientID: String, includeLibrary: Bool = false) throws {
    guard clientID.wholeMatch(of: /[A-Za-z0-9]{32}/) != nil else { throw SpotifyError.config }
    self.clientID = clientID
    verifier = Self.nonce()
    state = Self.nonce()
    let challenge = SHA256.hash(data: Data(verifier.utf8))
    let playback = "user-read-playback-state user-modify-playback-state"
    let library =
      "user-follow-read user-library-read playlist-read-private user-read-recently-played"
    var parts = URLComponents()
    parts.scheme = "https"
    parts.host = "accounts.spotify.com"
    parts.path = "/authorize"
    parts.queryItems = [
      URLQueryItem(name: "response_type", value: "code"),
      URLQueryItem(name: "client_id", value: clientID),
      URLQueryItem(name: "redirect_uri", value: Self.redirect),
      URLQueryItem(name: "scope", value: includeLibrary ? playback + " " + library : playback),
      URLQueryItem(name: "state", value: state),
      URLQueryItem(name: "code_challenge_method", value: "S256"),
      URLQueryItem(name: "code_challenge", value: Self.base64URL(Data(challenge))),
    ]
    guard let url = parts.url else { throw SpotifyError.config }
    self.url = url
  }

  func code(from response: URL) throws -> String {
    guard var parts = URLComponents(url: response, resolvingAgainstBaseURL: false),
      let items = parts.queryItems
    else { throw SpotifyError.callback }
    parts.query = nil
    guard parts.string == Self.redirect,
      items.filter({ $0.name == "state" }) == [URLQueryItem(name: "state", value: state)]
    else { throw SpotifyError.callback }
    if items.contains(where: { $0.name == "error" }) { throw SpotifyError.denied }
    let codes = items.filter { $0.name == "code" }
    guard codes.count == 1, let code = codes.first?.value, !code.isEmpty else {
      throw SpotifyError.callback
    }
    return code
  }

  private static func nonce() -> String {
    var generator = SystemRandomNumberGenerator()
    return base64URL(Data((0..<48).map { _ in UInt8.random(in: .min ... .max, using: &generator) }))
  }

  private static func base64URL(_ data: Data) -> String {
    data.base64EncodedString()
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "=", with: "")
  }
}
