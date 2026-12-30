/// Read-only views of a listener’s Spotify library.
public enum SpotifyCollection: String, CaseIterable, Sendable {
  case artists = "Followed artists"
  case playlists = "Playlists"
  case tracks = "Liked songs"
  case recent = "Recently played"

  var path: String {
    switch self {
    case .artists: "me/following"
    case .playlists: "me/playlists"
    case .tracks: "me/tracks"
    case .recent: "me/player/recently-played"
    }
  }

  var destination: String {
    switch self {
    case .artists: "artist"
    case .playlists: "playlist"
    case .tracks, .recent: "track"
    }
  }
}
