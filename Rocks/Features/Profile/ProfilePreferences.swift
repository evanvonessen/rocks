import SwiftUI

struct ProfilePreferences: View {
  @Environment(SpotifyStore.self) private var spotify
  @Environment(ShowLibrary.self) private var library

  var body: some View {
    Section("Your music") {
      if spotify.client != nil {
        NavigationLink("Spotify") { SpotifySettings() }
      }
      Button("Pick artists") { library.choosingArtists = true }
      artistList(liked: true)
      artistList(liked: false)
    }

    Section("Settings") {
      Button {
        library.choosingAreas = true
      } label: {
        LabeledContent("Concert areas", value: areas)
      }
      .foregroundStyle(.white)
      NavigationLink("Your data") { DataUseView() }
    }
  }

  private var areas: String {
    let cities = library.preferences.areas.sorted()
    return cities.isEmpty ? "All areas" : cities.joined(separator: ", ")
  }

  private func artistList(liked: Bool) -> some View {
    let profile = library.preferences
    let artists = liked ? profile.likedArtists : profile.passedArtists
    return NavigationLink {
      ArtistHistory(liked: liked)
    } label: {
      LabeledContent(liked ? "Liked artists" : "Passed artists", value: String(artists.count))
    }
    .accessibilityIdentifier(liked ? "liked-artists" : "passed-artists")
  }
}
