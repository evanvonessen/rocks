import SwiftUI

struct RootTabs: View {
  @Environment(AccountStore.self) private var account

  var body: some View {
    TabView {
      Tab("For You", systemImage: "house.fill") { HomeView() }
      Tab("Discover", systemImage: "sparkles") { DiscoverView() }
      Tab("Listen", systemImage: "waveform") { ListenView().id(account.session?.handle) }
      Tab("Concerts", systemImage: "ticket.fill") { ConcertsView() }
      Tab("Profile", systemImage: "person.fill") { ProfileView() }
    }
  }
}
