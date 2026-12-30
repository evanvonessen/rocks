import SwiftUI

struct RootTabs: View {
  var body: some View {
    TabView {
      Tab("For You", systemImage: "house.fill") { HomeView() }
      Tab("Discover", systemImage: "sparkles") { DiscoverView() }
      Tab("Listen", systemImage: "waveform") { ListenView() }
      Tab("Concerts", systemImage: "ticket.fill") { ConcertsView() }
      Tab("Profile", systemImage: "person.fill") { ProfileView() }
    }
  }
}
