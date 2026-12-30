import Foundation
@testable import SpotifyRemote
import Testing

@MainActor
struct SpotifyLibraryTests {
  private let scopes: Set<String> = [
    "user-follow-read", "playlist-read-private", "user-library-read", "user-read-recently-played",
  ]

  private func client(allowed: Bool) -> SpotifyClient {
    let tokens = SpotifyTokens(clientID: "test") { request in
      #expect(allowed)
      #expect(request.httpMethod == "GET")
      let url = try #require(request.url)
      #expect(url.host() == "api.spotify.com")
      let http = try #require(
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
      let item = #"{"id":"0123456789abcdefghijAB","name":"A","artists":[{"name":"B"}]}"#
      let reply: String
      switch url.path {
      case "/v1/me/following":
        #expect(url.query()?.contains("type=artist") == true)
        reply = #"{"artists":{"items":[\#(item)]}}"#
      case "/v1/me/playlists":
        reply = #"{"items":[null,\#(item),{"id":"../path","name":"C"}]}"#
      case "/v1/me/tracks", "/v1/me/player/recently-played":
        reply = #"{"items":[{"track":null},{"track":\#(item)}]}"#
      default: throw URLError(.badURL)
      }
      return (Data(reply.utf8), http)
    }
    let session = SpotifySession(
      token: "access", refreshToken: "grant", expires: .distantFuture, scopes: allowed ? scopes : []
    )
    return SpotifyClient(tokens: tokens, session: session) { _ in }
  }

  @Test func requiresSeparateLibraryPermission() async throws {
    let api = client(allowed: false)
    await #expect(throws: SpotifyError.denied) { try await api.browse(.recent) }
  }

  @Test(arguments: SpotifyCollection.allCases)
  func opensOnlyCanonicalSpotifyLinks(_ collection: SpotifyCollection) async throws {
    let entries = try await client(allowed: true).browse(collection)
    #expect(entries.count == 1)
    let item = try #require(entries.first)
    #expect(item.name == "A")
    #expect(item.url.host() == "open.spotify.com")
    #expect(item.url.path == "/\(collection.destination)/0123456789abcdefghijAB")
  }
}
