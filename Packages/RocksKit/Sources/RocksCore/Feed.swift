/// A catalog and the matching preference revision that produced its ordering.
public struct Feed: Codable, Sendable {
  /// The revision required when saving changes to this snapshot.
  public let version: Int
  /// The account choices in effect when the service ordered the shows.
  public let preferences: Preferences
  /// The complete upcoming calendar, including shows outside the selected cities.
  public let concerts: [Concert]
  /// Ordered show identifiers for the listener’s home screen.
  public let forYou: [String]
  /// Ordered show identifiers for discovery and the listening queue.
  public let discover: [String]

  /// Resolves show identifiers against this snapshot without sorting the results.
  public var lineup: Lineup {
    let index = Dictionary(concerts.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    return Lineup(
      recommended: forYou.compactMap { index[$0] },
      newArtists: discover.compactMap { index[$0] })
  }
}
