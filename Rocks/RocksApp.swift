import RocksCore
import SwiftUI

@main
struct RocksApp: App {
  @State private var spotify = SpotifyStore()
  @State private var account = AccountStore()
  @State private var library = ShowLibrary()
  @State private var social = SocialStore()

  var body: some Scene {
    WindowGroup {
      RootTabs()
        .task(id: account.session?.token) { await library.connect(account) }
        .task(id: account.session?.token) { await social.connect(account) }
        .disabled(library.saving)
        .sheet(item: $library.selected) { ConcertDetails(show: $0) }
        .sheet(isPresented: $library.choosingAreas) { AreaPicker() }
        .sheet(isPresented: $library.choosingArtists) {
          ArtistPicker(
            selection: ArtistSelection(shows: library.concerts, preferences: library.preferences))
        }
        .alert(
          "Rocks",
          isPresented: Binding(
            get: { library.notice != nil },
            set: { if !$0 { library.notice = nil } }
          )
        ) {
          Button("OK") { library.notice = nil }
        } message: {
          Text(library.notice ?? "")
        }
        .environment(library)
        .environment(account)
        .environment(spotify)
        .environment(social)
        .preferredColorScheme(.dark)
        .tint(Palette.lime)
    }
  }
}
