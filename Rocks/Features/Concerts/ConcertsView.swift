import RocksCore
import SwiftUI

struct ConcertsView: View {
  @Environment(ShowLibrary.self) private var library
  @State private var query = ""
  @State private var onlySaved = false

  private var shows: [Concert] {
    (onlySaved ? library.saved : library.local).filter { $0.matches(query) }
  }

  var body: some View {
    NavigationStack {
      ScrollView {
        LazyVStack(alignment: .leading, spacing: 0) {
          Picker("Show list", selection: $onlySaved) {
            Text("Upcoming").tag(false)
            Text("Saved").tag(true)
          }
          .pickerStyle(.segmented)
          .padding(.vertical, 12)
          if shows.isEmpty {
            emptyResults
          } else {
            ForEach(shows) { show in ConcertRow(show: show) }
          }
        }
        .padding(.horizontal, 18)
      }
      .refreshable { await library.refresh() }
      .scrollDismissesKeyboard(.immediately)
      .background(Palette.ink)
      .navigationTitle("Concerts")
      .toolbar { ToolbarItem(placement: .topBarTrailing) { AreaButton() } }
      .searchable(text: $query, prompt: "Artist, venue or city")
    }
  }

  @ViewBuilder
  private var emptyResults: some View {
    if !query.isEmpty {
      ContentUnavailableView.search(text: query)
    } else if onlySaved {
      ContentUnavailableView(
        "No saved shows", systemImage: "bookmark",
        description: Text("Tap a bookmark to keep a show here."))
    } else {
      ContentUnavailableView {
        Label("No upcoming shows", systemImage: "ticket")
      } actions: {
        AreaButton()
      }
    }
  }
}
