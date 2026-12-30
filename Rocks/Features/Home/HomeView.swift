import RocksCore
import SwiftUI

struct HomeView: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    NavigationStack {
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 0) {
          header {
            RocksLogo()
              .frame(maxWidth: .infinity, alignment: .leading)
            AreaButton()
          }
          .padding(.vertical, 12)
          if let show = library.lineup.recommended.first {
            FeaturedShow(show: show)
            DiscoveryPrompts()
            let more = library.lineup.recommended.dropFirst()
            if !more.isEmpty {
              Text("More for you")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 26)
              ForEach(more) { item in ConcertRow(show: item) }
            }
          } else {
            ContentUnavailableView {
              Label("No matches here", systemImage: "music.note.list")
            } description: {
              Text("Choose another area or revisit your passed artists in Profile.")
            } actions: {
              AreaButton()
            }
          }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 20)
      }
      .refreshable { await library.refresh() }
      .background(Palette.ink)
      .toolbar(.hidden, for: .navigationBar)
    }
  }

  private var header: AnyLayout {
    typeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
      : AnyLayout(HStackLayout())
  }
}
