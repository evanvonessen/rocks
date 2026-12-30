import SwiftUI

struct SpotifyPlayerView: View {
  @Environment(SpotifyStore.self) private var spotify
  @Environment(\.scenePhase) private var scene
  @State private var player = SpotifyPlayer()
  @State private var attempt = 0
  let artist: String

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if let track = player.selected {
        HStack {
          play
          VStack(alignment: .leading, spacing: 3) {
            Text(track.name).font(.headline)
            Text(track.credits).font(.footnote).foregroundStyle(Palette.quiet)
            if track.explicit { Text("Explicit").font(.caption2.bold()) }
          }
          Spacer()
          choices
        }
        TrackScrubber(player: player)
        if let link = track.link {
          Link(destination: link) {
            HStack {
              SpotifyLogo()
              Spacer()
              Label("Open", systemImage: "arrow.up.right").font(.footnote.bold())
            }
            .foregroundStyle(.white)
            .frame(minHeight: 44)
          }
          .accessibilityLabel("Open \(track.name) in Spotify")
        }
      } else if player.error == nil {
        ProgressView("Finding songs on Spotify")
          .frame(maxWidth: .infinity, minHeight: 70)
      }
      if let error = player.error {
        Text(error).font(.footnote).foregroundStyle(Palette.quiet)
        HStack {
          Button("Retry") { attempt += 1 }
          Spacer()
          MusicLink(artist: artist)
        }
      }
    }
    .padding(.horizontal, 16).padding(.vertical, 10)
    .background(Palette.surface, in: .rect(cornerRadius: 18))
    .task(id: scene == .active ? attempt : nil) {
      if scene == .active { await player.observe(artist, through: spotify) }
    }
  }

  private var play: some View {
    Button {
      player.toggle()
    } label: {
      Image(systemName: player.playing ? "pause.fill" : "play.fill")
        .frame(width: 48, height: 48)
        .foregroundStyle(Palette.ink)
        .background(.white, in: .circle)
    }
    .accessibilityLabel(player.playing ? "Pause on Spotify" : "Play on Spotify")
    .disabled(!player.canToggle)
  }

  private var choices: some View {
    Menu("Choose song", systemImage: "ellipsis.circle") {
      ForEach(player.choices) { track in
        Button(track.explicit ? "\(track.name) · Explicit" : track.name) {
          player.select(track.id)
        }
      }
    }
    .labelStyle(.iconOnly)
    .frame(width: 44, height: 44)
    .disabled(player.busy)
  }
}
