import CryptoKit
import Foundation
@testable import SpotifyRemote
import Testing

struct SpotifyLoginTests {
  private let clientID = String(repeating: "a", count: 32)

  @Test func requestsOnlyPlaybackByDefault() throws {
    let login = try SpotifyLogin(clientID: clientID)
    let second = try SpotifyLogin(clientID: clientID)
    #expect(login.state != second.state)
    #expect(login.verifier != second.verifier)
    let query = try #require(
      URLComponents(url: login.url, resolvingAgainstBaseURL: false)?.queryItems)
    let fields = Dictionary(uniqueKeysWithValues: query.map { ($0.name, $0.value ?? "") })
    #expect(login.url.host() == "accounts.spotify.com")
    #expect(fields["scope"] == "user-read-playback-state user-modify-playback-state")
    #expect(fields["code_challenge_method"] == "S256")
    #expect(fields["code_verifier"] == nil)
    let digest = SHA256.hash(data: Data(login.verifier.utf8))
    let challenge = try #require(fields["code_challenge"])
      .replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    #expect(Data(base64Encoded: challenge + "=") == Data(digest))
  }

  @Test func rejectsUnexpectedOrAmbiguousCallbacks() throws {
    let login = try SpotifyLogin(clientID: clientID)
    let root = SpotifyLogin.redirect
    let valid = "\(root)?code=song&state=\(login.state)"
    for url in [
      "\(root)?code=song&state=other", "\(root)?state=\(login.state)",
      "\(valid)&state=\(login.state)", "\(valid)&code=again", "\(valid)#other",
      valid.replacingOccurrences(of: "callback", with: "wrong"),
    ] {
      let callback = try #require(URL(string: url))
      #expect(throws: SpotifyError.callback) { try login.code(from: callback) }
    }
  }

  @Test func usesTheVerifierOnlyForTokenExchange() async throws {
    let login = try SpotifyLogin(clientID: clientID)
    let callback = try #require(
      URL(string: "\(SpotifyLogin.redirect)?code=abc%2B%26&state=\(login.state)"))
    let tokens = SpotifyTokens(clientID: clientID) { request in
      let url = try #require(request.url)
      #expect(url.absoluteString == "https://accounts.spotify.com/api/token")
      #expect(request.httpMethod == "POST")
      #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
      let body = try #require(request.httpBody)
      let form = String(decoding: body, as: UTF8.self)
      #expect(form.contains("code=abc%2B%26"))
      #expect(form.removingPercentEncoding?.contains(login.verifier) == true)
      #expect(!form.contains("client_secret"))
      let reply = """
        {"access_token":"access","token_type":"Bearer","expires_in":3600,"refresh_token":"first"}
        """
      let http = try #require(
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
      return (Data(reply.utf8), http)
    }
    let auth = try await tokens.redeem(login, callback: callback)
    #expect(auth.token == "access")
    #expect(!auth.includesLibrary)
  }
}
