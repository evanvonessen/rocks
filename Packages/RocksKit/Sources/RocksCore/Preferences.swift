/// The listener's explicit choices in Rocks.
public struct Preferences: Codable, Equatable, Sendable {
  /// Selected city names, where an empty set admits every city.
  public var areas: Set<String> = []
  /// Whether recommendations may include strong matches beyond the selected cities.
  public var allowTravel = false
  /// Artist names the listener chose explicitly, including openers.
  public private(set) var likedArtists: Set<String> = []
  /// Headliners to skip in suggestions until the listener reconsiders.
  public private(set) var passedArtists: Set<String> = []
  /// Private bookmarks keyed by show, independent of any reposts to friends.
  public var savedShows: Set<String> = []

  /// Starts with all cities visible and no artist decisions or bookmarks.
  public init() {}

  /// Replaces a previous choice, with nil making the artist eligible again.
  public mutating func decide(on artist: String, like: Bool?) {
    likedArtists.remove(artist)
    passedArtists.remove(artist)
    if like == true { likedArtists.insert(artist) }
    if like == false { passedArtists.insert(artist) }
  }

  /// Checks the city filter alone, without any recommendation exceptions.
  public func includes(_ show: Concert) -> Bool {
    areas.isEmpty || areas.contains(show.venue.city)
  }

  /// Returns true if a favorite appears anywhere on the bill.
  public func knows(_ show: Concert) -> Bool {
    likedArtists.contains(show.headliner) || !likedArtists.isDisjoint(with: show.openers)
  }
}
