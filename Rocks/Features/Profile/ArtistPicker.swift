import RocksCore
import SwiftUI

struct ArtistPicker: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(\.dismiss) private var dismiss
  @State private var query = ""
  @State var selection: ArtistSelection

  private var results: [String] {
    let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return selection.artists.filter { search.isEmpty || $0.localizedStandardContains(search) }
  }

  var body: some View {
    NavigationStack {
      List {
        Section {
          ForEach(results, id: \.self) { artist in
            choice(artist)
          }
        } header: {
          Text("Headliners and opening acts · \(selection.selected.count) selected")
        }
      }
      .scrollContentBackground(.hidden)
      .background(Palette.ink)
      .overlay {
        if results.isEmpty {
          if query.isEmpty {
            ContentUnavailableView("No artists on the calendar", systemImage: "music.mic")
          } else {
            ContentUnavailableView.search(text: query)
          }
        }
      }
      .searchable(text: $query, prompt: "Search the lineup")
      .navigationTitle("Pick artists")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") {
            library.update { selection.apply(to: &$0) }
            dismiss()
          }
        }
      }
    }
  }

  private func choice(_ artist: String) -> some View {
    let liked = selection.selected.contains(artist)
    return Button {
      selection.toggle(artist)
    } label: {
      HStack(spacing: 14) {
        PosterArt(artist: artist).frame(width: 40, height: 40).clipShape(.circle)
        Text(artist).font(.headline).foregroundStyle(.white)
        Spacer()
        Image(systemName: liked ? "heart.fill" : "heart")
          .foregroundStyle(liked ? Palette.lime : Palette.quiet)
      }
      .frame(minHeight: 46)
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(artist)
    .accessibilityValue(liked ? "Liked" : "Off")
  }
}
