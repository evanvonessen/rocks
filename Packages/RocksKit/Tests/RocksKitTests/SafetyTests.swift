import Foundation
@testable import RocksAPI
import RocksCore
import Testing

struct SafetyTests {
  @Test func transmitsOnlyTheSelectedReportCategory() async throws {
    let origin = try #require(ServiceOrigin("https://example.org"))
    let session = try JSONDecoder().decode(
      RocksSession.self, from: Data(#"{"handle":"sky","token":"example"}"#.utf8))
    let client = RocksClient(origin: origin) { request in
      let url = try #require(request.url)
      #expect(url.path == "/v1/reports/shore")
      #expect(request.httpMethod == "POST")
      let data = try #require(request.httpBody)
      let fields = try JSONDecoder().decode([String: String].self, from: data)
      #expect(fields == ["reason": "spam"])
      let reply = try #require(
        HTTPURLResponse(url: url, statusCode: 204, httpVersion: nil, headerFields: nil))
      return (Data(), reply)
    }
    try await client.report("Shore", reason: .spam, session: session)
  }

  @Test func toleratesActivityFromAnOlderServer() throws {
    let data = Data(#"{"incoming":[],"outgoing":[],"friends":[],"posts":[]}"#.utf8)
    let activity = try JSONDecoder().decode(FriendActivity.self, from: data)
    #expect(activity.blocked == nil)
  }
}
