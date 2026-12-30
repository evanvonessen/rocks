import SwiftUI

@main
struct RocksApp: App {
  @State private var account = AccountStore()
  @State private var library = ShowLibrary()

  var body: some Scene {
    WindowGroup {
      RootTabs()
        .task(id: account.session?.token) { await library.connect(account) }
        .disabled(library.saving)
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
        .environment(account)
        .preferredColorScheme(.dark)
        .tint(Palette.lime)
    }
  }
}
