import RocksCore
import SwiftUI

struct DiscoverView: View {
  @Environment(ShowLibrary.self) private var library

  var body: some View {
    NavigationStack {
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 12) {
          Text("Get to know a new artist before the show.")
            .font(.subheadline).foregroundStyle(Palette.quiet)
          if library.lineup.listeningQueue.isEmpty {
            ContentUnavailableView(
              "You’re caught up", systemImage: "checkmark.circle",
              description: Text("Try another area or revisit your passes in Profile."))
          } else {
            ForEach(library.lineup.listeningQueue) { show in
              DiscoveryTile(show: show)
            }
          }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 16)
      }
      .background(Palette.ink)
      .navigationTitle("Discover")
      .toolbar { ToolbarItem(placement: .topBarTrailing) { AreaButton() } }
    }
  }
}
