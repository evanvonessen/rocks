import SwiftUI

@main
struct RocksApp: App {
  @State private var library = ShowLibrary()

  var body: some Scene {
    WindowGroup {
      ConcertsView()
        .sheet(item: $library.selected) { ConcertDetails(show: $0) }
        .sheet(isPresented: $library.choosingAreas) { AreaPicker() }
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
        .preferredColorScheme(.dark)
        .tint(Palette.lime)
    }
  }
}
