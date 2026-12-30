#if DEBUG && targetEnvironment(simulator)
  import Foundation

  extension SpotifyClient {
    public static func preview() -> SpotifyClient {
      let player = PreviewPlayer()
      let tokens = SpotifyTokens(clientID: "preview") { try await player.send($0) }
      let session = SpotifySession(
        token: "preview", refreshToken: "", expires: .distantFuture, scopes: [])
      return SpotifyClient(tokens: tokens, session: session) { _ in }
    }
  }
#endif
