import Foundation

/// Restrictions and position for the selected track on an active Spotify device.
public struct SpotifyPlayback: Decodable, Sendable {
  private struct Device: Decodable, Sendable {
    let id: String?
    let isRestricted: Bool
  }

  private struct Item: Decodable, Sendable {
    let id: String?
  }

  private struct Actions: Decodable, Sendable {
    let disallows: [String: Bool]?
  }

  private let device: Device
  private let item: Item?
  private let actions: Actions?
  private let progressMs: Int?
  public let isPlaying: Bool

  func isCurrent(_ track: SpotifyTrack) -> Bool { item?.id == track.id }

  public var position: Int { max(0, progressMs ?? 0) }
  public var canSeek: Bool { permitted("seeking") && progressMs != nil }
  public var canToggle: Bool { permitted(isPlaying ? "pausing" : "resuming") }

  var target: [URLQueryItem] {
    guard let id = device.id else { return [] }
    return [URLQueryItem(name: "device_id", value: id)]
  }

  private func permitted(_ action: String) -> Bool {
    !device.isRestricted && actions?.disallows?[action] != true
  }
}
