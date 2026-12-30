/// Mutual friends and requests visible only to the two involved accounts.
public struct FriendActivity: Decodable, Sendable {
  /// Handles of mutual friends who can see the listener’s reposts.
  public let friends: [String]
  /// Requests waiting for this listener to accept or decline.
  public let incoming: [String]
  /// Invitations that the other listener can still accept.
  public let outgoing: [String]
  /// Accounts this listener blocked, or nil if the service predates blocking.
  public let blocked: [String]?
  /// Upcoming concert reposts from this listener and mutual friends, newest first.
  public let posts: [ConcertPost]

  /// Reports whether this author has already reposted the specified show.
  public func shared(_ concertID: String, by author: String) -> Bool {
    posts.contains { $0.author == author && $0.concertID == concertID }
  }
}
