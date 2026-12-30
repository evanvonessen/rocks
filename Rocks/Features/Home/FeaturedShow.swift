import RocksCore
import SwiftUI

struct FeaturedShow: View {
  @Environment(ShowLibrary.self) private var library
  let show: Concert

  var body: some View {
    ZStack(alignment: .topTrailing) {
      Button {
        library.selected = show
      } label: {
        VStack(alignment: .leading, spacing: 0) {
          artwork
          details
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface)
        .clipShape(.rect(cornerRadius: 22))
      }
      .buttonStyle(.plain)
      .accessibilityIdentifier("featured-show")
      .accessibilityValue(show.headliner)
      SaveShowButton(show: show)
        .background(.black.opacity(0.72), in: .circle)
        .padding(14)
    }
  }

  private var artwork: some View {
    PosterArt(artist: show.headliner)
      .frame(height: 220)
      .overlay {
        LinearGradient(
          colors: [.clear, .black.opacity(0.2), .black.opacity(0.91)],
          startPoint: .top, endPoint: .bottom)
      }
      .overlay(alignment: .topLeading) {
        Text(show.soldOut ? "SOLD OUT" : show.kind.rawValue.uppercased())
          .font(.caption2.bold()).tracking(1.3)
          .foregroundStyle(.black)
          .padding(.horizontal, 10).padding(.vertical, 6)
          .background(.white, in: .capsule)
          .padding(16)
      }
      .overlay(alignment: .bottomLeading) {
        Text(show.headliner)
          .font(.system(size: 55, weight: .black).width(.compressed))
          .tracking(-1.4)
          .lineLimit(2).minimumScaleFactor(0.52)
          .foregroundStyle(.white)
          .padding(.horizontal, 18).padding(.bottom, 12)
      }
  }

  private var details: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 6) {
        if !show.openers.isEmpty {
          Text("With \(show.openers.joined(separator: ", "))").font(.subheadline)
        }
        Text(show.dateAndTime).font(.subheadline.bold()).foregroundStyle(Palette.lime)
        Text("\(show.venue.name) · \(show.venue.city)")
          .font(.subheadline).foregroundStyle(Palette.quiet)
      }
      Spacer(minLength: 0)
      Image(systemName: "info.circle").font(.title3)
        .accessibilityLabel("Show details")
    }
    .padding(18)
  }
}
