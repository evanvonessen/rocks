/// A repost with the responses the current account is allowed to see.
public struct ConcertPost: Decodable, Sendable, Identifiable {
  public let author: String
  public let concertID: String
  public let companions: [String]

  public var id: String { "\(author)/\(concertID)" }
}
