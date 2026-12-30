import RocksCore
import SwiftUI

struct ArtistCard: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(SpotifyStore.self) private var spotify
  @GestureState private var drag: CGFloat = 0
  @State private var exit: CGFloat = 0
  let show: Concert
  let decide: (Bool) -> Void

  var body: some View {
    VStack(spacing: 18) {
      card
        .accessibilityIdentifier("artist-card")
        .overlay(alignment: .top) { cue }
        .rotationEffect(.degrees(reduceMotion ? 0 : (exit + drag) / 28))
        .offset(x: exit + drag)
        .simultaneousGesture(swipe)
      actions {
        action(like: false)
        action(like: true)
      }
    }
    .disabled(exit != 0)
    .sensoryFeedback(.impact(weight: .light), trigger: exit)
  }

  private var actions: AnyLayout {
    typeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 42))
  }

  private var card: some View {
    VStack(alignment: .leading, spacing: 0) {
      PosterArt(artist: show.headliner)
        .aspectRatio(spotify.connected ? 1.95 : 1.35, contentMode: .fit)
        .frame(maxWidth: .infinity)
      VStack(alignment: .leading, spacing: 6) {
        Text(show.genre.uppercased()).font(.caption.bold()).tracking(1)
          .foregroundStyle(Palette.lime)
        Text(show.headliner).font(.largeTitle.bold())
        Text("\(show.venue.city) · \(show.venue.name)")
          .font(.subheadline).foregroundStyle(Palette.quiet)
      }
      .padding(18)
    }
    .background(Palette.surface)
    .clipShape(.rect(cornerRadius: 23))
    .contentShape(.rect)
    .accessibilityElement(children: .combine)
    .accessibilityLabel(show.headliner)
    .accessibilityHint("Swipe right to like, left to pass.")
  }

  private var swipe: some Gesture {
    DragGesture(minimumDistance: 18)
      .updating($drag) { value, state, _ in
        if abs(value.translation.width) > abs(value.translation.height) {
          state = value.translation.width
        }
      }
      .onEnded { value in
        let distance = value.translation.width
        guard abs(distance) > abs(value.translation.height) else { return }
        if abs(distance) > 80
          || (abs(distance) > 30 && abs(value.predictedEndTranslation.width) > 140)
        {
          choose(like: distance > 0)
        }
      }
  }

  @ViewBuilder
  private var cue: some View {
    if abs(drag) > 18 {
      Text(drag > 0 ? "LIKE" : "PASS")
        .font(.title.bold()).tracking(2)
        .foregroundStyle(drag > 0 ? Palette.lime : Palette.coral)
        .padding(.horizontal, 22).padding(.vertical, 12)
        .background(Palette.ink, in: .capsule)
        .padding(28)
    }
  }

  private func action(like: Bool) -> some View {
    Button {
      choose(like: like)
    } label: {
      Label(like ? "Like" : "Pass", systemImage: like ? "heart.fill" : "xmark")
        .font(.headline)
        .padding(.horizontal, 22)
        .padding(.vertical, typeSize.isAccessibilitySize ? 12 : 0)
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil, minHeight: 54)
        .background(like ? Palette.lime : Palette.surface, in: .capsule)
        .foregroundStyle(like ? Palette.ink : .white)
    }
    .accessibilityLabel(like ? "Like \(show.headliner)" : "Pass \(show.headliner)")
  }

  private func choose(like: Bool) {
    guard exit == 0 else { return }
    if reduceMotion {
      decide(like)
      return
    }
    withAnimation(.easeOut(duration: 0.19)) {
      exit = like ? 640 : -640
    } completion: {
      exit = 0
      decide(like)
    }
  }
}
