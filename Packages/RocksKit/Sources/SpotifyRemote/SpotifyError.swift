import Foundation

/// Failures the listener can act on without exposing Spotify’s raw responses.
public enum SpotifyError: LocalizedError, Sendable {
  case config
  case callback
  case denied
  case expired
  case offlinePlayer
  case restricted
  case rateLimited
  case unavailable
  case differentTrack
  case noMatch

  /// A recovery suggestion suitable for display beside the failed control.
  public var errorDescription: String? {
    switch self {
    case .config: "Spotify isn’t configured for this build."
    case .callback: "Couldn’t verify Spotify’s response. Connect again."
    case .denied: "Spotify access wasn’t granted."
    case .expired: "Reconnect Spotify to continue."
    case .offlinePlayer: "Open Spotify and play a song to activate a device."
    case .restricted: "Spotify can’t play this here. Check Premium and device availability."
    case .rateLimited: "Spotify is busy. Try again in a little while."
    case .unavailable: "Couldn’t reach Spotify. Try again."
    case .differentTrack: "Playback changed in Spotify. Choose a song to continue."
    case .noMatch: "No matching tracks found. Try searching in Spotify."
    }
  }
}
