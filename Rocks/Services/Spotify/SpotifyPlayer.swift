import Foundation
import Observation
import SpotifyRemote

@MainActor
@Observable
final class SpotifyPlayer {
  private var connection: SpotifyStore?
  private var measuredAt = Date.now
  private(set) var choices: [SpotifyTrack] = []
  private(set) var selected: SpotifyTrack?
  private(set) var playback: SpotifyPlayback?
  private(set) var busy = false
  private(set) var error: String?

  var playing: Bool { playback?.isPlaying == true }
  var canToggle: Bool { !busy && (playback?.canToggle ?? true) }
  var canSeek: Bool { !busy && playback?.canSeek == true }
  var duration: Double { Double(selected?.duration ?? 1) / 1000 }

  func seconds(at date: Date) -> Double {
    let elapsed = playing ? max(0, date.timeIntervalSince(measuredAt)) : 0
    return min(duration, Double(playback?.position ?? 0) / 1000 + elapsed)
  }

  func observe(_ artist: String, through connection: SpotifyStore) async {
    guard let client = connection.client, connection.connected else { return }
    self.connection = connection
    error = nil
    do {
      if choices.isEmpty {
        choices = try await client.tracks(by: artist)
        selected = choices.first
      }
      while !Task.isCancelled {
        if !busy, let selected {
          let state = try await client.playback(for: selected)
          if !busy, self.selected?.id == selected.id { apply(state) }
        }
        try await Task.sleep(for: .seconds(12))
      }
    } catch {
      if !Task.isCancelled { report(error) }
    }
  }

  func select(_ id: String) {
    guard !busy, let track = choices.first(where: { $0.id == id }) else { return }
    selected = track
    apply(nil)
    perform { client, track in try await client.play(track) }
  }

  func toggle() {
    let current = playback
    perform { client, track in
      if let current {
        try await client.setPlaying(!current.isPlaying, track: track)
      } else {
        try await client.play(track)
      }
    }
  }

  func seek(to seconds: Double) {
    guard canSeek, seconds.isFinite else { return }
    let position = Int(min(duration, max(0, seconds)) * 1000)
    perform { client, track in try await client.seek(to: position, in: track) }
  }

  private func perform(
    _ change: @escaping @MainActor (SpotifyClient, SpotifyTrack) async throws -> Void
  ) {
    guard let client = connection?.client, let selected, !busy else { return }
    busy = true
    error = nil
    Task {
      defer { busy = false }
      do {
        try await change(client, selected)
        // Spotify acknowledges a command before the device has necessarily applied it.
        try await Task.sleep(for: .milliseconds(450))
        apply(try await client.playback(for: selected))
      } catch {
        if connection?.client === client { report(error) }
      }
    }
  }

  private func apply(_ state: SpotifyPlayback?) {
    playback = state
    measuredAt = .now
  }

  private func report(_ failure: Error) {
    if failure is CancellationError { return }
    apply(nil)
    error = (failure as? SpotifyError)?.errorDescription ?? "Couldn’t reach Spotify."
    if failure as? SpotifyError == .expired { connection?.report(failure) }
  }
}
