import Foundation
@testable import RocksAPI
import RocksCore
import Testing

struct RocksClientTests {
  private func sampleSession() throws -> RocksSession {
    let data = Data(#"{"handle":"fern","token":"example"}"#.utf8)
    return try JSONDecoder().decode(RocksSession.self, from: data)
  }

  @Test func sendsRevisionAndRejectsStaleChanges() async throws {
    let origin = try #require(ServiceOrigin("https://example.org"))
    let client = RocksClient(origin: origin) { request in
      #expect(request.httpMethod == "PUT")
      #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer example")
      let url = try #require(request.url)
      #expect(url.path == "/v1/me/preferences")
      let body = try #require(request.httpBody)
      let json = try JSONSerialization.jsonObject(with: body) as? [String: Any]
      #expect(json?["version"] as? Int == 42)
      let response = try #require(
        HTTPURLResponse(url: url, statusCode: 409, httpVersion: nil, headerFields: nil))
      return (Data(#"{"detail":"Refresh first."}"#.utf8), response)
    }
    do {
      _ = try await client.update(Preferences(), version: 42, session: sampleSession())
      Issue.record("Expected a conflict")
    } catch let error as ServiceError {
      #expect(error.status == 409)
      #expect(error.errorDescription == "Refresh first.")
    }
  }

  @Test func keepsPasswordsOutOfURLs() async throws {
    let origin = try #require(ServiceOrigin("https://example.org"))
    let client = RocksClient(origin: origin) { request in
      #expect(request.httpMethod == "POST")
      let url = try #require(request.url)
      #expect(url.absoluteString == "https://example.org/v1/accounts")
      #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
      let response = try #require(
        HTTPURLResponse(url: url, statusCode: 201, httpVersion: nil, headerFields: nil))
      return (Data(#"{"handle":"fern","token":"example"}"#.utf8), response)
    }
    let account = try await client.signIn(
      handle: "fern", password: "winter at the shore", registering: true)
    #expect(account.handle == "fern")
  }

  @Test func rejectsDanglingFeedReferences() async throws {
    let origin = try #require(ServiceOrigin("https://example.org"))
    let client = RocksClient(origin: origin) { request in
      let url = try #require(request.url)
      let response = try #require(
        HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
      let body = """
        {"version":1, "preferences":{"areas":[],"allowTravel":false,"likedArtists":[],
          "passedArtists":[], "savedShows":[]}, "concerts":[], "forYou":["gone"],"discover":[]}
        """
      return (Data(body.utf8), response)
    }
    await #expect(throws: URLError.self) { try await client.feed(sampleSession()) }
  }
}
