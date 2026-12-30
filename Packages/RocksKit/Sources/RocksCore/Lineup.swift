/// Event order from the service or a chronological list when using the app offline.
public struct Lineup: Sendable {
  public let recommended: [Concert]
  public let newArtists: [Concert]

  public init(recommended: [Concert], newArtists: [Concert]) {
    self.recommended = recommended
    self.newArtists = newArtists
  }

  /// Keeps a tour with multiple dates from taking several turns in the listening queue.
  public var listeningQueue: [Concert] {
    var seen: Set<String> = []
    return newArtists.filter { seen.insert($0.headliner).inserted }
  }

  public static func local(_ shows: [Concert], preferences: Preferences) -> Lineup {
    let visible = shows.filter { show in
      !preferences.passedArtists.contains(show.headliner)
        && (preferences.includes(show) || (preferences.allowTravel && preferences.knows(show)))
    }
    let known = visible.filter(preferences.knows)
    let new = visible.filter { !preferences.likedArtists.contains($0.headliner) }
    return Lineup(recommended: known + visible.filter { !preferences.knows($0) }, newArtists: new)
  }
}
