import RocksCore
import SwiftUI

struct ConcertRow: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(\.dynamicTypeSize) private var typeSize
  let show: Concert

  var body: some View {
    HStack(alignment: .top, spacing: 2) {
      Button {
        library.selected = show
      } label: {
        HStack(alignment: .top, spacing: 14) {
          if !typeSize.isAccessibilitySize {
            PosterArt(artist: show.headliner)
              .frame(width: 74, height: 94)
              .clipShape(.rect(cornerRadius: 9))
          }
          billing
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      VStack(spacing: 2) {
        SaveShowButton(show: show)
        Button {
          library.selected = show
        } label: {
          Image(systemName: "info.circle")
            .font(.body.weight(.medium))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(Palette.quiet)
            .frame(width: 44, height: 44)
            .contentShape(.rect)
        }
        .accessibilityLabel("Show details for \(show.headliner)")
      }
      .padding(.top, -8)
    }
    .buttonStyle(.plain)
    .padding(.vertical, 15)
    .overlay(alignment: .bottom) { Divider() }
  }

  private var billing: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(show.dateAndTime)
        .font(.caption.weight(.semibold)).foregroundStyle(Palette.lime)
      Text(show.headliner)
        .font(.title3.weight(.bold)).foregroundStyle(.white)
      if !show.openers.isEmpty {
        Text(show.openers.joined(separator: "  ·  "))
          .font(.subheadline).foregroundStyle(.white)
      }
      Text("\(show.venue.name) · \(show.venue.city)")
        .font(.footnote).foregroundStyle(Palette.quiet)
      HStack(spacing: 8) {
        Text(show.kind.rawValue.capitalized)
        if show.soldOut { Text("Sold out").foregroundStyle(Palette.coral) }
      }
      .font(.caption.weight(.medium)).foregroundStyle(Palette.quiet)
    }
    .fixedSize(horizontal: false, vertical: true)
  }
}
