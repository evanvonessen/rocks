import RocksCore
import SwiftUI

struct DiscoveryTile: View {
  @Environment(ShowLibrary.self) private var library
  let show: Concert

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Button {
        library.selected = show
      } label: {
        PosterArt(artist: show.headliner)
          .frame(height: 128)
          .overlay(alignment: .bottomLeading) {
            Text(show.genre).font(.caption.bold())
              .padding(.vertical, 6).padding(.horizontal, 10)
              .background(.black, in: .capsule).padding(12)
          }
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Show details for \(show.headliner)")
      HStack(spacing: 10) {
        Button {
          library.selected = show
        } label: {
          VStack(alignment: .leading, spacing: 5) {
            Text(show.headliner).font(.title2.bold())
            Text("\(show.venue.city) · \(show.localDate(.dateTime.month().day()))")
              .font(.subheadline).foregroundStyle(Palette.quiet)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .multilineTextAlignment(.leading)
          .contentShape(.rect)
        }
        .buttonStyle(.plain)
        Button {
          library.decide(show.headliner, like: true)
        } label: {
          Image(systemName: "heart").font(.title3)
            .frame(width: 46, height: 46).background(.white.opacity(0.09), in: .circle)
        }
        .accessibilityLabel("Like \(show.headliner)")
      }
      .padding(16)
    }
    .background(Palette.surface)
    .clipShape(.rect(cornerRadius: 18))
  }
}
