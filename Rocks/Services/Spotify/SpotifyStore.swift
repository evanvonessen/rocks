import AuthenticationServices
import Foundation
import Observation
import SpotifyRemote

@MainActor
@Observable
final class SpotifyStore {
  private(set) var client: SpotifyClient?
  private(set) var connected = false
  private(set) var libraryAllowed = false
  private(set) var connecting = false
  private(set) var error: String?
  typealias Authorize = @MainActor (URL, String) async throws -> URL
  @ObservationIgnored private var authorize: Authorize?

  /// A change of Rocks account ends access to the previous listener’s Spotify session.
  func configure(handle: String?, authorize: @escaping Authorize) {
    if client != nil { disconnect() }
    client = nil
    self.authorize = authorize
    #if DEBUG && targetEnvironment(simulator)
      let environment = ProcessInfo.processInfo.environment
      if environment["ROCKS_TEST_LIBRARY"] != nil, let mode = environment["ROCKS_TEST_SPOTIFY"],
        mode == "player" || mode == "library"
      {
        client = SpotifyClient.preview(includeLibrary: mode == "library")
        sync()
        return
      }
    #endif
    guard let id = AppConfiguration.spotifyClientID else { return }
    let user = handle.map { "member.\($0)" } ?? "guest"
    let key = KeychainItem(account: "spotify.\(id).\(user)")
    do {
      let grant = try key.read(SpotifySession.self)
      client = SpotifyClient(clientID: id, session: grant) { next in
        if let next {
          try key.write(next)
        } else {
          try key.remove()
        }
      }
      sync()
    } catch {
      self.error = "The saved Spotify connection is unavailable."
    }
  }

  func connect(includeLibrary: Bool = false) async {
    guard let client, let authorize, !connecting else { return }
    error = nil
    connecting = true
    defer { connecting = false }
    do {
      let login = try client.login(includeLibrary: includeLibrary)
      let callback = try await authorize(login.url, SpotifyLogin.callbackScheme)
      guard self.client === client else { return }
      try await client.connect(login, callback: callback)
      sync()
    } catch ASWebAuthenticationSessionError.canceledLogin {
      return
    } catch {
      guard self.client === client else { return }
      self.error = (error as? SpotifyError)?.errorDescription ?? "Couldn’t connect Spotify."
    }
  }

  func disconnect() {
    error = nil
    do {
      try client?.disconnect()
    } catch {
      self.error = "Couldn’t clear the saved Spotify connection. Retry after unlocking this iPhone."
    }
    sync()
  }

  func report(_ failure: Error) {
    if failure as? SpotifyError == .expired { disconnect() }
    error = (failure as? SpotifyError)?.errorDescription ?? "Couldn’t reach Spotify."
  }

  private func sync() {
    connected = client?.connected == true
    libraryAllowed = client?.includesLibrary == true
  }
}
