import RocksCore
import SwiftUI

struct ProfileView: View {
  @Environment(ShowLibrary.self) private var library

  @State private var showingLogin = false
  @State private var showingDeletion = false

  var body: some View {
    NavigationStack {
      List {
        AccountSection(showingLogin: $showingLogin, showingDeletion: $showingDeletion)

        Section("Your music") {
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
        }
      }
      .scrollContentBackground(.hidden)
      .background(Palette.ink)
      .navigationTitle("Profile")
      .sheet(isPresented: $showingLogin) { AccountForm() }
      .sheet(isPresented: $showingDeletion) { DeleteAccountView() }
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
