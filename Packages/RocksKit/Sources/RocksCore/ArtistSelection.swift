import Foundation

/// An editable list of independently billed performers, including opening acts.
public struct ArtistSelection: Sendable {
  /// Unique names on the current bill plus any favorites missing from this calendar.
  public let artists: [String]
  /// Favorites as they would appear if the listener saved the edit now.
  public private(set) var selected: Set<String>
  private let initial: Set<String>

  /// Starts an edit with all existing favorites selected.
  public init(shows: [Concert], preferences: Preferences) {
    initial = preferences.likedArtists
    selected = initial
    let lineup = shows.flatMap { [$0.headliner] + $0.openers }
    artists = initial.union(lineup).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
  }

  /// Changes the pending selection without touching the saved profile.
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
