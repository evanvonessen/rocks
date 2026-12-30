import Foundation
@testable import RocksAPI
import RocksCore
import Testing

struct FriendsTests {
  @Test func identifiesAPostByOwnerAndConcert() throws {
    let json = """
      {"outgoing": [], "incoming": ["leslie"], "friends": ["cam"],
       "posts":[{"concertID":"show","author":"cam","companions":["lily"]},
                {"concertID":"show","author":"lily","companions":[]}]}
      """
    let activity = try JSONDecoder().decode(FriendActivity.self, from: Data(json.utf8))
    #expect(activity.shared("show", by: "lily"))
    #expect(!activity.shared("show", by: "nobody"))
    #expect(Set(activity.posts.map(\.id)).count == 2)
  }

  @Test func malformedHandlesDoNotReachTheNetwork() async throws {
    let origin = try #require(ServiceOrigin("https://example.org"))
    let account = try JSONDecoder().decode(
      RocksSession.self, from: Data(#"{"handle":"cam","token":"example"}"#.utf8))
    let client = RocksClient(origin: origin) { _ in
      Issue.record("Unexpected network request")
      throw URLError(.badURL)
    }
    await #expect(throws: URLError.self) {
      try await client.friend("../me", add: true, session: account)
    }
  }
}
