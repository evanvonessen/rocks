import RocksCore
import SwiftUI

struct ListenView: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(SpotifyStore.self) private var spotify
  @State private var previous: String?

  var body: some View {
    NavigationStack {
      ScrollView {
        if let current = library.lineup.listeningQueue.first {
          VStack(spacing: 18) {
            ArtistCard(show: current) { like in
              previous = current.headliner
              library.decide(current.headliner, like: like)
            }
            .id(current.headliner)
            if spotify.connected {
              SpotifyPlayerView(artist: current.headliner)
                .id(current.headliner)
            } else {
              if spotify.client != nil {
                NavigationLink("Connect Spotify") { SpotifySettings() }
                  .font(.headline)
              }
              MusicLink(artist: current.headliner)
            }
          }
          .padding(.horizontal, 20)
          .padding(.vertical, 10)
        } else {
          ContentUnavailableView(
            "You’re caught up", systemImage: "headphones",
            description: Text("Revisit a pass in Profile or choose another area."))
        }
      }
      .background(Palette.ink)
      .navigationTitle("Listen")
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button("Undo", systemImage: "arrow.uturn.backward") {
            if let previous {
              library.decide(previous, like: nil)
              self.previous = nil
            }
          }
          .disabled(previous == nil)
        }
        ToolbarItem(placement: .topBarTrailing) { AreaButton() }
      }
    }
  }
}
