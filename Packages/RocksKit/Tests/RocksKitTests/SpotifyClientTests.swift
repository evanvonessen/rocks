import Foundation
@testable import SpotifyRemote
import Testing

@MainActor
struct SpotifyClientTests {
  private let expired = SpotifySession(
    token: "old", refreshToken: "keep", expires: .distantPast, scopes: [])

  @Test func refreshRetainsTheOriginalGrantAndSharesOneRenewal() async throws {
    var writes: [SpotifySession] = []
    let tokens = SpotifyTokens(clientID: "test") { request in
      let url = try #require(request.url)
      let http = try #require(
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
      if url.host() == "accounts.spotify.com" {
        #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
        let json = #"{"access_token":"new","token_type":"Bearer","expires_in":3600}"#
        return (Data(json.utf8), http)
      }
      #expect(url.host() == "api.spotify.com")
      #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer new")
      return (Data(), http)
    }
    let client = SpotifyClient(tokens: tokens, session: expired) { auth in
      if let auth { writes.append(auth) }
    }
    async let first = client.request("search")
    async let second = client.request("me/player")
    _ = try await (first, second)
    #expect(writes.count == 1)
    #expect(writes.first?.refreshToken == "keep")
  }

  @Test func disconnectDropsTheGrantEvenIfStorageIsUnavailable() async throws {
    let tokens = SpotifyTokens(clientID: "test") { _ in
      Issue.record("A disconnected session must never make a request")
      throw URLError(.badURL)
    }
    let client = SpotifyClient(tokens: tokens, session: expired) { _ in
      throw CocoaError(.fileWriteNoPermission)
    }
    #expect(throws: CocoaError.self) { try client.disconnect() }
    #expect(!client.connected)
    await #expect(throws: SpotifyError.expired) { try await client.request("search") }
  }

  @Test func rejectsRedirectsInsteadOfTreatingThemAsSuccess() async throws {
    let tokens = SpotifyTokens(clientID: "test") { request in
      let url = try #require(request.url)
      let http = try #require(
        HTTPURLResponse(
          url: url, statusCode: 307, httpVersion: nil,
          headerFields: ["Location": "https://example.org/"]))
      return (Data(), http)
    }
    let client = SpotifyClient(tokens: tokens, session: expired) { _ in
      Issue.record("Unexpected session change")
    }
    await #expect(throws: SpotifyError.unavailable) { try await client.request("search") }
  }
}
