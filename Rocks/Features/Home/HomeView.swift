import RocksCore
import SwiftUI

struct HomeView: View {
  @Environment(ShowLibrary.self) private var library

  var body: some View {
    NavigationStack {
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 0) {
          HStack {
            RocksLogo()
            Spacer()
            AreaButton()
          }
          .padding(.vertical, 12)
          if let show = library.lineup.recommended.first {
            FeaturedShow(show: show)
            if library.preferences.areas.isEmpty { chooseCities }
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

  private var chooseCities: some View {
    Button {
      library.choosingAreas = true
    } label: {
      HStack(spacing: 12) {
        Image(systemName: "mappin.and.ellipse")
          .foregroundStyle(Palette.lime)
        Text("Where do you go to shows?")
          .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
        Spacer()
        Image(systemName: "chevron.right").font(.caption).foregroundStyle(Palette.quiet)
      }
      .padding(.horizontal, 14)
      .frame(minHeight: 52)
      .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.18)))
    }
    .padding(.top, 14)
  }
}
