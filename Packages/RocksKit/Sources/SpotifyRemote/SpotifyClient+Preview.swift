#if DEBUG && targetEnvironment(simulator)
  import Foundation

  extension SpotifyClient {
    public static func preview(includeLibrary: Bool = false) -> SpotifyClient {
      let player = PreviewPlayer()
      let tokens = SpotifyTokens(clientID: "preview") { try await player.send($0) }
      let scopes: Set<String> = [
        "user-follow-read", "user-library-read", "playlist-read-private",
        "user-read-recently-played",
      ]
      let session = SpotifySession(
        token: "preview", refreshToken: "", expires: .distantFuture,
        scopes: includeLibrary ? scopes : [])
      return SpotifyClient(tokens: tokens, session: session) { _ in }
    }
  }
#endif
