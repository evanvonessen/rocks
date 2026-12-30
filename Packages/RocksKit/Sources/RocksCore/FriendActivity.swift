/// Mutual friends and requests visible only to the two involved accounts.
public struct FriendActivity: Decodable, Sendable {
  public let friends: [String]
  public let incoming: [String]
  public let outgoing: [String]
  public let blocked: [String]?
  public let posts: [ConcertPost]

  public func shared(_ concertID: String, by author: String) -> Bool {
    posts.contains { $0.author == author && $0.concertID == concertID }
  }
}
