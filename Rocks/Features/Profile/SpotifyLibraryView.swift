import SwiftUI

struct SpotifyLibraryView: View {
  @Environment(SpotifyStore.self) private var spotify
  @Environment(\.dismiss) private var dismiss
  @State private var browser = SpotifyBrowser()

  var body: some View {
    List {
      Section {
        SpotifyLogo().frame(maxWidth: .infinity, minHeight: 50)
        Picker("Collection", selection: $browser.selection) {
          ForEach(browser.collections, id: \.self) { collection in
            Text(collection.rawValue).tag(collection)
          }
        }
        .accessibilityIdentifier("spotify-collection")
      }
      if browser.loading {
        ProgressView("Loading from Spotify")
      } else if let error = browser.error {
        Text(error)
        Button("Retry") { Task { await browser.load(through: spotify) } }
      } else if browser.items.isEmpty {
        Text("Nothing here yet.").foregroundStyle(Palette.quiet)
      } else {
        entries
      }
    }
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
    .navigationTitle("Spotify library")
    .navigationBarTitleDisplayMode(.inline)
    .task(id: browser.selection) { await browser.load(through: spotify) }
    .onChange(of: spotify.libraryAllowed) { if !spotify.libraryAllowed { dismiss() } }
    .onDisappear { browser.clear() }
  }

  private var entries: some View {
    Section {
      ForEach(Array(browser.items.enumerated()), id: \.offset) { _, item in
        Link(destination: item.url) {
          HStack {
            VStack(alignment: .leading, spacing: 4) {
              Text(item.name).font(.headline).foregroundStyle(.white)
              if let detail = item.detail {
                Text(detail).font(.subheadline).foregroundStyle(Palette.quiet)
              }
              if item.explicit { Text("Explicit").font(.caption2.bold()) }
            }
            Spacer()
            Image(systemName: "arrow.up.right").accessibilityHidden(true)
          }
          .frame(minHeight: 44)
        }
      }
      if let link = URL(string: "https://open.spotify.com/collection") {
        Link("Open library in Spotify", destination: link)
      }
    } footer: {
      Text("Up to 20 entries. Open Spotify for the full list.")
    }
  }
}
