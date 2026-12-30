import Foundation
@testable import SpotifyRemote
import Testing

@MainActor
struct SpotifyPlayerTests {
  private static let song = """
    {"id":"0123456789abcdefghijAB","name":"Signal","duration_ms":120000,"explicit":false,
     "artists":[{"name":"Far Shore"}]}
    """

  private func client(
    _ response: @escaping @Sendable (URLRequest) throws -> String
  ) -> SpotifyClient {
    let tokens = SpotifyTokens(clientID: "test") { request in
      let url = try #require(request.url)
      #expect(url.host() == "api.spotify.com")
      let reply = try response(request)
      let http = try #require(
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
      return (Data(reply.utf8), http)
    }
    let session = SpotifySession(
      token: "access", refreshToken: "grant", expires: .distantFuture, scopes: [])
    return SpotifyClient(tokens: tokens, session: session) { _ in }
  }

  private func selected() throws -> SpotifyTrack {
    try JSONDecoder().decode(SpotifyTrack.self, from: Data(Self.song.utf8))
  }

  @Test func choosesAnExactArtistCreditAndRequestsOneTrack() async throws {
    let song = Self.song
    let api = client { request in
      if request.httpMethod == "GET" {
        let url = try #require(request.url)
        #expect(url.path == "/v1/search")
        let other = song.replacingOccurrences(of: "Far Shore", with: "Far Shore Orchestra")
        return #"{"tracks":{"items":[\#(other),null,\#(song)]}}"#
      }
      #expect(request.url?.path == "/v1/me/player/play")
      #expect(request.httpMethod == "PUT")
      let data = try #require(request.httpBody)
      let body = try JSONDecoder().decode([String: [String]].self, from: data)
      #expect(body["uris"] == ["spotify:track:0123456789abcdefghijAB"])
      return ""
    }
    let songs = try await api.tracks(by: "far shore")
    #expect(songs.count == 1)
    let track = try #require(songs.first)
    try await api.play(track)
  }

  @Test func clampsSeekAndTargetsTheVerifiedDevice() async throws {
    let api = client { request in
      if request.httpMethod == "GET" {
        return """
          {"device":{"id":"phone","is_restricted":false},"item":{"id":"0123456789abcdefghijAB"},
           "is_playing":true,"progress_ms":3000,"actions":{"disallows":{}}}
          """
      }
      let url = try #require(request.url)
      #expect(request.httpMethod == "PUT")
      #expect(url.path == "/v1/me/player/seek")
      #expect(url.query() == "position_ms=119999&device_id=phone")
      return ""
    }
    try await api.seek(to: 200000, in: selected())
  }

  @Test func respectsPlaybackRestrictionsAndTrackChanges() async throws {
    let api = client { request in
      #expect(request.httpMethod == "GET")
      return """
        {"device":{"id":"phone","is_restricted":false},"item":{"id":"0123456789abcdefghijAB"},
         "is_playing":true,"progress_ms":3000,"actions":{"disallows":{"seeking":true}}}
        """
    }
    let track = try selected()
    await #expect(throws: SpotifyError.restricted) { try await api.seek(to: 5, in: track) }
    let changed = client { request in
      #expect(request.httpMethod == "GET")
      return """
        {"device":{"id":"phone","is_restricted":false},"item":{"id":"other"},
         "is_playing":true,"progress_ms":600}
        """
    }
    await #expect(throws: SpotifyError.differentTrack) {
      try await changed.setPlaying(false, track: track)
    }
  }
}
