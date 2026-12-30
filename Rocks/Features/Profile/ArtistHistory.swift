import SwiftUI

struct ArtistHistory: View {
  @Environment(ShowLibrary.self) private var library
  let liked: Bool

  private var artists: [String] {
    let preferences = library.preferences
    return (liked ? preferences.likedArtists : preferences.passedArtists)
      .sorted()
  }

  var body: some View {
    List {
      Section {
        ForEach(artists, id: \.self) { artist in
          HStack(spacing: 12) {
            PosterArt(artist: artist).frame(width: 46, height: 46).clipShape(.circle)
            Text(artist).font(.headline)
            Spacer()
            Button("Undo") { library.decide(artist, like: nil) }
              .accessibilityLabel("Undo choice for \(artist)")
              .buttonStyle(.borderless)
              .frame(minHeight: 44)
          }
        }
      } footer: {
        Text("Undo a choice to put an artist back in Listen.")
      }
    }
    .navigationTitle(liked ? "Liked artists" : "Passed artists")
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
  }
}
