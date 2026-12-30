/// The listener's explicit choices in Rocks.
public struct Preferences: Codable, Equatable, Sendable {
  public var areas: Set<String> = []
  public var allowTravel = false
  public private(set) var likedArtists: Set<String> = []
  public private(set) var passedArtists: Set<String> = []
  public var savedShows: Set<String> = []

  public init() {}

  /// Replaces a previous choice, with nil making the artist eligible again.
  public mutating func decide(on artist: String, like: Bool?) {
    likedArtists.remove(artist)
    passedArtists.remove(artist)
    if like == true { likedArtists.insert(artist) }
    if like == false { passedArtists.insert(artist) }
  }

  public func includes(_ show: Concert) -> Bool {
    areas.isEmpty || areas.contains(show.venue.city)
  }

  public func knows(_ show: Concert) -> Bool {
    likedArtists.contains(show.headliner) || !likedArtists.isDisjoint(with: show.openers)
  }
}
