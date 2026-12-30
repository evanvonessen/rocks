import AuthenticationServices
import SwiftUI

struct RootTabs: View {
  @Environment(\.webAuthenticationSession) private var browser
  @Environment(SpotifyStore.self) private var spotify
  @Environment(AccountStore.self) private var account

  var body: some View {
    TabView {
      Tab("For You", systemImage: "house.fill") { HomeView() }
      Tab("Discover", systemImage: "sparkles") { DiscoverView() }
      Tab("Listen", systemImage: "waveform") { ListenView().id(account.session?.handle) }
      Tab("Concerts", systemImage: "ticket.fill") { ConcertsView() }
      Tab("Profile", systemImage: "person.fill") { ProfileView() }
    }
    .onChange(of: account.session?.handle, initial: true) {
      spotify.configure(handle: account.session?.handle) { [browser] url, scheme in
        try await browser.authenticate(
          using: url, callback: .customScheme(scheme), preferredBrowserSession: .ephemeral,
          additionalHeaderFields: [:])
      }
    }
  }
}
