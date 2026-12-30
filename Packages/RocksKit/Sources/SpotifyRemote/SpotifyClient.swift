import Foundation
import Transport

/// Keeps one Spotify authorization independent from the listener’s Rocks account.
@MainActor
public final class SpotifyClient {
  private let tokens: SpotifyTokens
  private let persist: (SpotifySession?) throws -> Void
  private var session: SpotifySession?
  private var renewal: Task<SpotifySession, Error>?
  private var revision = 0

  /// Whether a local grant exists, even if the next request needs to renew it.
  public var connected: Bool { session != nil }
  /// Whether this connection may read all four library collections.
  public var includesLibrary: Bool { session?.includesLibrary == true }

  /// Restores an optional grant and saves later renewals through the caller’s store.
  public convenience init(
    clientID: String, session: SpotifySession?, persist: @escaping (SpotifySession?) throws -> Void
  ) {
    let transport = PrivateTransport()
    self.init(
      tokens: SpotifyTokens(clientID: clientID, send: transport.send),
      session: session, persist: persist)
  }

  init(
    tokens: SpotifyTokens, session: SpotifySession?,
    persist: @escaping (SpotifySession?) throws -> Void
  ) {
    self.tokens = tokens
    self.session = session
    self.persist = persist
  }

  /// Prepares a one-use sign-in, adding library scopes only when requested.
  public func login(includeLibrary: Bool) throws -> SpotifyLogin {
    try SpotifyLogin(clientID: tokens.clientID, includeLibrary: includeLibrary)
  }

  /// Validates the callback and stores the new grant before replacing an existing one.
  public func connect(_ login: SpotifyLogin, callback: URL) async throws {
    let before = revision
    let next = try await tokens.redeem(login, callback: callback)
    try Task.checkCancellation()
    guard before == revision else { throw CancellationError() }
    try persist(next)
    replace(with: next)
  }

  /// Drops local access immediately, even if deleting the saved grant fails.
  public func disconnect() throws {
    replace(with: nil)
    try persist(nil)
  }

  private func replace(with authorization: SpotifySession?) {
    revision += 1
    renewal?.cancel()
    renewal = nil
    session = authorization
  }

  private func credential() async throws -> SpotifySession {
    guard let current = session else { throw SpotifyError.expired }
    if current.expires.timeIntervalSinceNow > 60 { return current }
    if let renewal { return try await renewal.value }
    let before = revision
    let task = Task {
      defer { if revision == before { renewal = nil } }
      let next = try await tokens.refresh(current)
      try Task.checkCancellation()
      guard revision == before else { throw CancellationError() }
      try persist(next)
      session = next
      return next
    }
    renewal = task
    return try await task.value
  }

  func request(
    _ path: String, query: [URLQueryItem] = [], method: String = "GET", body: Data? = nil
  ) async throws -> Data {
    var parts = URLComponents()
    parts.scheme = "https"
    parts.host = "api.spotify.com"
    parts.path = "/v1/" + path
    parts.queryItems = query.isEmpty ? nil : query
    guard let url = parts.url else { throw SpotifyError.config }
    let before = revision
    let auth = try await credential()
    try Task.checkCancellation()
    guard before == revision else { throw CancellationError() }
    var request = URLRequest(url: url)
    request.httpMethod = method
    request.setValue("Bearer \(auth.token)", forHTTPHeaderField: "Authorization")
    if let body {
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
      request.httpBody = body
    }
    let (data, response) = try await tokens.send(request)
    try Task.checkCancellation()
    guard before == revision else { throw CancellationError() }
    try validate(response)
    return data
  }

  private func validate(_ response: URLResponse) throws {
    guard let http = response as? HTTPURLResponse else { throw SpotifyError.unavailable }
    switch http.statusCode {
    case 200..<300: return
    case 401: throw SpotifyError.expired
    case 403: throw SpotifyError.restricted
    case 404: throw SpotifyError.offlinePlayer
    case 429: throw SpotifyError.rateLimited
    default: throw SpotifyError.unavailable
    }
  }
}
