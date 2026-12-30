import SwiftUI

struct SpotifySettings: View {
  @Environment(SpotifyStore.self) private var spotify

  var body: some View {
    List {
      Section {
        SpotifyLogo()
          .frame(maxWidth: .infinity, minHeight: 54)
        Text("Listen plays music on your active Spotify device. Playback requires Spotify Premium.")
        Text("Your Spotify library and listening history stay separate from concert suggestions.")
      }
      if let error = spotify.error {
        Text(error).font(.subheadline).foregroundStyle(Palette.coral)
      }
      if spotify.connected {
        Section {
          if spotify.libraryAllowed {
            NavigationLink("Browse library") { SpotifyLibraryView() }
          } else {
            Button("Allow library browsing") {
              Task { await spotify.connect(includeLibrary: true) }
            }
            .disabled(spotify.connecting)
          }
        } footer: {
          Text("Browse followed artists, playlists, liked songs and recent plays on this device.")
        }
        Section {
          Label("Connected", systemImage: "checkmark.circle")
          Button("Disconnect Spotify", role: .destructive) { spotify.disconnect() }
        } footer: {
          Text(
            """
            Disconnecting removes Spotify access from this iPhone. You can also revoke access in \
            Spotify.
            """
          )
        }
      } else {
        Button("Connect Spotify") {
          Task { await spotify.connect() }
        }
        .disabled(spotify.connecting)
      }
      NavigationLink("Your data") { DataUseView() }
      if let settings = URL(string: "https://www.spotify.com/account/apps/") {
        Link("Manage access on Spotify", destination: settings)
      }
    }
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
    .navigationTitle("Spotify")
    .navigationBarTitleDisplayMode(.inline)
  }
}
