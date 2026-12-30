import Foundation

/// An editable list of independently billed performers, including opening acts.
public struct ArtistSelection: Sendable {
  public let artists: [String]
  public private(set) var selected: Set<String>
  private let initial: Set<String>

  public init(shows: [Concert], preferences: Preferences) {
    initial = preferences.likedArtists
    selected = initial
    let lineup = shows.flatMap { [$0.headliner] + $0.openers }
    artists = initial.union(lineup).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
  }

  public mutating func toggle(_ artist: String) {
    if !selected.insert(artist).inserted { selected.remove(artist) }
  }

  /// Preserve any unrelated changes made while the selection was open.
  public func apply(to preferences: inout Preferences) {
    for artist in selected.subtracting(initial) { preferences.decide(on: artist, like: true) }
    for artist in initial.subtracting(selected) where preferences.likedArtists.contains(artist) {
      preferences.decide(on: artist, like: nil)
    }
  }
}
