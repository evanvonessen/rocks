import SwiftUI

struct ConcertsView: View {
  var body: some View {
    NavigationStack {
      ContentUnavailableView("No upcoming shows", systemImage: "ticket")
        .navigationTitle("Concerts")
    }
  }
}
