/// A repost with the responses the current account is allowed to see.
public struct ConcertPost: Decodable, Sendable, Identifiable {
  /// The handle of the person who shared the concert.
  public let author: String
  /// The calendar key to resolve against the latest list of shows.
  public let concertID: String
  /// All positive replies for the author, or just the viewer’s own reply for a friend.
  public let companions: [String]

  /// The same show can appear once per author in a single feed.
  public var id: String { "\(author)/\(concertID)" }
}
