import SwiftUI

struct AccountSection: View {
  @Environment(AccountStore.self) private var account
  @State private var showingLogin = false
  @State private var showingDeletion = false

  var body: some View {
    Section {
      if let session = account.session {
        Label("@\(session.handle)", systemImage: "person.crop.circle.fill").font(.headline)
        Button("Sign out") { Task { await account.signOut() } }
        Button("Delete account", role: .destructive) { showingDeletion = true }
      } else if account.client != nil {
        Button {
          showingLogin = true
        } label: {
          Label("Sign in or join Rocks", systemImage: "person.crop.circle")
        }
      } else {
        Label("On this iPhone", systemImage: "iphone")
      }
      if let error = account.error {
        Text(error).font(.footnote).foregroundStyle(Palette.coral)
      }
    } footer: {
      if account.session == nil {
        Text("Guest choices stay on this device.")
      }
    }
    .disabled(account.busy)
    .sheet(isPresented: $showingLogin) { AccountForm() }
    .sheet(isPresented: $showingDeletion) { DeleteAccountView() }
  }
}
