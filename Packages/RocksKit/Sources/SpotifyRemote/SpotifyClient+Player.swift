import Foundation

extension SpotifyClient {
  private struct Search: Decodable {
    let tracks: SpotifyPage<SpotifyTrack>
  }

  /// Returns only tracks credited to the named artist, in Spotify’s search order.
  public func tracks(by artist: String) async throws -> [SpotifyTrack] {
    let query = [
      URLQueryItem(name: "q", value: "artist:\"\(artist)\""),
      URLQueryItem(name: "type", value: "track"),
      URLQueryItem(name: "limit", value: "5"),
    ]
    let data = try await request("search", query: query)
    let results = try JSONDecoder().decode(Search.self, from: data)
    let matches = results.tracks.items.compactMap { $0 }.filter { $0.matches(artist) }
    guard !matches.isEmpty else { throw SpotifyError.noMatch }
    return matches
  }

  /// Returns nil if the device is inactive or another track is playing.
  public func playback(for track: SpotifyTrack) async throws -> SpotifyPlayback? {
    let data = try await request("me/player")
    guard !data.isEmpty else { return nil }
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    let state = try decoder.decode(SpotifyPlayback.self, from: data)
    return state.isCurrent(track) ? state : nil
  }

  /// Starts just the selected track, replacing the current playback context.
  public func play(_ track: SpotifyTrack) async throws {
    let body = try JSONEncoder().encode(["uris": [track.uri]])
    _ = try await request("me/player/play", method: "PUT", body: body)
  }

  /// A different player or track may have taken over since the screen was last drawn.
  public func setPlaying(_ playing: Bool, track: SpotifyTrack) async throws {
    guard let current = try await playback(for: track) else { throw SpotifyError.differentTrack }
    guard playing != current.isPlaying else { return }
    guard current.canToggle else { throw SpotifyError.restricted }
    _ = try await request(
      playing ? "me/player/play" : "me/player/pause", query: current.target, method: "PUT")
  }

  /// Seeks in milliseconds on the verified device, clamped to the current track.
  public func seek(to milliseconds: Int, in track: SpotifyTrack) async throws {
    guard let current = try await playback(for: track) else { throw SpotifyError.differentTrack }
    guard current.canSeek else { throw SpotifyError.restricted }
    // Spotify advances to the next song when the seek exceeds the track length.
    let offset = max(0, min(milliseconds, track.duration - 1))
    let position = URLQueryItem(name: "position_ms", value: String(offset))
    _ = try await request("me/player/seek", query: [position] + current.target, method: "PUT")
  }
}
