import SwiftUI

struct DeleteAccountView: View {
  @Environment(AccountStore.self) private var account
  @Environment(\.dismiss) private var dismiss
  @State private var password = ""
  @State private var confirming = false
  @State private var message: String?

  var body: some View {
    NavigationStack {
      Form {
        Text("This permanently deletes your profile, choices, saved shows, posts and friendships.")
        SecureField("Current password", text: $password)
          .textContentType(.password)
        if let message {
          Text(message).foregroundStyle(Palette.coral)
        }
        Button("Delete my account", role: .destructive) { confirming = true }
          .disabled(password.isEmpty || account.busy)
      }
      .navigationTitle("Delete account")
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }.disabled(account.busy)
        }
      }
      .confirmationDialog(
        "Delete your account?", isPresented: $confirming, titleVisibility: .visible
      ) {
        Button("Delete permanently", role: .destructive) {
          Task { await remove() }
        }
      }
    }
    .interactiveDismissDisabled(account.busy)
  }

  private func remove() async {
    do {
      try await account.delete(password: password)
      dismiss()
    } catch {
      message = error.localizedDescription
    }
  }
}
