import RocksCore
import SwiftUI

struct SaveShowButton: View {
  @Environment(ShowLibrary.self) private var library
  let show: Concert

  var body: some View {
    let saved = library.preferences.savedShows.contains(show.id)
    Button {
      library.toggleSaved(show)
    } label: {
      Image(systemName: saved ? "bookmark.fill" : "bookmark")
        .font(.body.weight(.semibold))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .foregroundStyle(saved ? Palette.lime : .white)
        .frame(width: 44, height: 44)
        .contentShape(.rect)
    }
    .accessibilityLabel(saved ? "Unsave \(show.headliner)" : "Save \(show.headliner)")
    .sensoryFeedback(.selection, trigger: saved)
  }
}
