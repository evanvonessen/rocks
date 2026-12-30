/// A catalog and the matching preference revision that produced its ordering.
public struct Feed: Codable, Sendable {
  public let version: Int
  public let preferences: Preferences
  public let concerts: [Concert]
  public let forYou: [String]
  public let discover: [String]

  public var lineup: Lineup {
    let index = Dictionary(concerts.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    return Lineup(
      recommended: forYou.compactMap { index[$0] },
      newArtists: discover.compactMap { index[$0] })
  }
}
