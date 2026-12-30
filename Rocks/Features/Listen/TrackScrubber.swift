import SwiftUI

struct TrackScrubber: View {
  let player: SpotifyPlayer
  @State private var preview: Double?

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { tick in
      let position = preview ?? player.seconds(at: tick.date)
      VStack(spacing: 2) {
        if player.canSeek || preview != nil {
          slider(position)
        } else {
          ProgressView(value: position, total: player.duration)
            .accessibilityLabel("Playback position")
        }
        HStack {
          Text(time(position))
          Spacer()
          Text(time(player.duration))
        }
        .font(.caption.monospacedDigit())
        .foregroundStyle(Palette.quiet)
      }
    }
  }

  private func slider(_ position: Double) -> some View {
    Slider(
      value: Binding(get: { preview ?? position }, set: { preview = $0 }),
      in: 0...player.duration
    ) { editing in
      guard !editing, let preview else { return }
      player.seek(to: preview)
      self.preview = nil
    }
    .accessibilityLabel("Seek in Spotify")
    .accessibilityValue(time(position))
    .accessibilityAdjustableAction { direction in
      player.seek(to: position + (direction == .increment ? 10 : -10))
    }
  }

  private func time(_ seconds: Double) -> String {
    Duration.seconds(seconds.rounded(.down)).formatted(.time(pattern: .minuteSecond))
  }
}
