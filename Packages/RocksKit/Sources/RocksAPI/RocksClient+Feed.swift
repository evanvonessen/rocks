import Foundation
import RocksCore

extension RocksClient {
  private struct Update: Encodable {
    let version: Int
    let preferences: Preferences
  }

  /// Fetches a consistent snapshot and rejects references to missing or duplicate shows.
  public func feed(_ session: RocksSession) async throws -> Feed {
    let data = try await request("GET", "feed", session: session)
    return try decodeFeed(data)
  }

  /// A stale revision is rejected so that another device's choices cannot be overwritten.
  public func update(
    _ preferences: Preferences, version: Int, session: RocksSession
  ) async throws -> Feed {
    let body = try JSONEncoder().encode(Update(version: version, preferences: preferences))
    let data = try await request("PUT", "me/preferences", session: session, body: body)
    return try decodeFeed(data)
  }

  private func decodeFeed(_ data: Data) throws -> Feed {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let feed = try decoder.decode(Feed.self, from: data)
    let ids = Set(feed.concerts.map(\.id))
    guard ids.count == feed.concerts.count,
      Set(feed.forYou).count == feed.forYou.count,
      Set(feed.discover).count == feed.discover.count,
      ids.isSuperset(of: feed.forYou), ids.isSuperset(of: feed.discover)
    else { throw URLError(.cannotParseResponse) }
    return feed
  }
}
