import Foundation
import RocksCore

extension RocksClient {
  /// Fetches the current requests, connections and upcoming posts visible to this session.
  public func activity(_ session: RocksSession) async throws -> FriendActivity {
    let data = try await request("GET", "social", session: session)
    return try JSONDecoder().decode(FriendActivity.self, from: data)
  }

  /// An invitation to someone who already invited you accepts their request.
  public func friend(_ handle: String, add: Bool, session: RocksSession) async throws {
    let person = try pathComponent(handle.lowercased())
    _ = try await request(add ? "PUT" : "DELETE", "friends/\(person)", session: session)
  }

  /// Publishes or removes a repost without changing the listener’s private bookmarks.
  public func share(_ id: String, enabled: Bool, session: RocksSession) async throws {
    let show = try pathComponent(id)
    _ = try await request(enabled ? "PUT" : "DELETE", "posts/\(show)", session: session)
  }

  /// Adds or withdraws a private offer to join the friend who shared this show.
  public func attend(
    _ post: ConcertPost, joining: Bool, session: RocksSession
  ) async throws {
    let person = try pathComponent(post.author)
    let show = try pathComponent(post.concertID)
    _ = try await request(
      joining ? "PUT" : "DELETE", "posts/\(person)/\(show)/attendance", session: session)
  }

  /// Blocking cuts existing ties and plans, which unblocking does not restore.
  public func block(_ handle: String, enabled: Bool, session: RocksSession) async throws {
    let person = try pathComponent(handle.lowercased())
    _ = try await request(enabled ? "PUT" : "DELETE", "blocks/\(person)", session: session)
  }

  /// Sends a category and the reported handle without attaching the listener’s activity.
  public func report(_ handle: String, reason: ReportReason, session: RocksSession) async throws {
    let person = try pathComponent(handle.lowercased())
    let body = try JSONEncoder().encode(["reason": reason])
    _ = try await request("POST", "reports/\(person)", session: session, body: body)
  }

  private func pathComponent(_ value: String) throws -> String {
    guard value.wholeMatch(of: /[a-zA-Z0-9_-]{1,96}/) != nil else {
      throw URLError(.badURL)
    }
    return value
  }
}
