import SwiftUI

struct AccountSettingsView: View {
  @Environment(AccountStore.self) private var account
  @State private var showingDeletion = false

  var body: some View {
    List {
      ProfilePreferences()
      Section {
        Button("Sign out") { Task { await account.signOut() } }
        Button("Delete account", role: .destructive) { showingDeletion = true }
      }
      .disabled(account.busy)
    }
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
    .navigationTitle("Account settings")
    .navigationBarTitleDisplayMode(.inline)
    .sheet(isPresented: $showingDeletion) { DeleteAccountView() }
  }
}
