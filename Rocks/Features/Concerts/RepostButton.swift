import RocksCore
import SwiftUI

struct RepostButton: View {
  @Environment(AccountStore.self) private var account
  @Environment(SocialStore.self) private var social
  @State private var showingLogin = false

  let show: Concert

  var body: some View {
    if let session = account.session {
      let shared = social.activity?.shared(show.id, by: session.handle) == true
      Button {
        Task { await social.share(show, enabled: !shared) }
      } label: {
        Label(
          shared ? "Remove repost" : "Repost to friends",
          systemImage: shared ? "checkmark.circle.fill" : "arrow.2.squarepath"
        )
        .frame(maxWidth: .infinity, minHeight: 44)
      }
      .buttonStyle(.bordered)
      .disabled(social.busy || social.activity == nil)
      if let error = social.error {
        Text(error).font(.footnote).foregroundStyle(Palette.coral)
        Button("Retry") { Task { await social.refresh() } }
      }
    } else if account.client != nil {
      Button {
        showingLogin = true
      } label: {
        Label("Sign in to repost", systemImage: "arrow.2.squarepath")
          .frame(maxWidth: .infinity, minHeight: 44)
      }
      .sheet(isPresented: $showingLogin) { AccountForm() }
    }
  }
}
