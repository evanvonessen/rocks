import Foundation

struct SpotifyTokens: Sendable {
  let clientID: String
  let send: @Sendable (URLRequest) async throws -> (Data, URLResponse)

  private struct Response: Decodable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let refreshToken: String?
    let scope: String?
  }

  func redeem(_ login: SpotifyLogin, callback: URL) async throws -> SpotifySession {
    guard login.clientID == clientID else { throw SpotifyError.config }
    return try await post([
      "code": login.code(from: callback),
      "grant_type": "authorization_code",
      "redirect_uri": SpotifyLogin.redirect,
      "code_verifier": login.verifier,
    ])
  }

  func refresh(_ current: SpotifySession) async throws -> SpotifySession {
    try await post(
      ["grant_type": "refresh_token", "refresh_token": current.refreshToken], current: current)
  }

  private func post(_ fields: [String: String], current: SpotifySession? = nil) async throws
    -> SpotifySession
  {
    guard let url = URL(string: "https://accounts.spotify.com/api/token") else {
      throw SpotifyError.config
    }
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    var form = fields
    form["client_id"] = clientID
    let body = try form.sorted(by: { $0.key < $1.key }).map { key, value in
      guard let text = value.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else {
        throw SpotifyError.callback
      }
      return "\(key)=\(text)"
    }.joined(separator: "&")
    request.httpBody = Data(body.utf8)
    let (data, response) = try await send(request)
    guard let http = response as? HTTPURLResponse else { throw SpotifyError.unavailable }
    if http.statusCode == 400 || http.statusCode == 401 { throw SpotifyError.expired }
    guard http.statusCode == 200 else { throw SpotifyError.unavailable }
    return try decode(data, current: current)
  }

  private func decode(_ data: Data, current: SpotifySession?) throws -> SpotifySession {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let response = try decoder.decode(Response.self, from: data)
    guard response.tokenType.lowercased() == "bearer", !response.accessToken.isEmpty,
      response.expiresIn > 0, let refresh = response.refreshToken ?? current?.refreshToken,
      !refresh.isEmpty
    else { throw SpotifyError.expired }
    let scopes = response.scope.map { Set($0.split(separator: " ").map(String.init)) }
    return SpotifySession(
      token: response.accessToken, refreshToken: refresh,
      expires: Date(timeIntervalSinceNow: TimeInterval(response.expiresIn)),
      scopes: scopes ?? current?.scopes ?? [])
  }
}
