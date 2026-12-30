import SwiftUI

struct AccountForm: View {
  @Environment(AccountStore.self) private var account
  @Environment(\.dismiss) private var dismiss
  @State private var handle = ""
  @State private var password = ""
  @State private var create = false
  @State private var message: String?

  var body: some View {
    NavigationStack {
      Form {
        Picker("Account", selection: $create) {
          Text("Sign in").tag(false)
          Text("Create account").tag(true)
        }
        .pickerStyle(.segmented)
        Section {
          TextField("Handle", text: $handle)
            .textContentType(.username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
          SecureField("Password", text: $password)
            .textContentType(create ? .newPassword : .password)
        } footer: {
          if create {
            Text(
              """
              Choose 3–24 letters, numbers or underscores and a password of 12–128 characters. \
              Friends can find you by your handle.
              """
            )
          }
        }
        if let message {
          Text(message).foregroundStyle(Palette.coral)
        }
        Section {
          Button(create ? "Join Rocks" : "Continue") {
            Task { await submit() }
          }
          .disabled(!valid || account.busy)
        } footer: {
          Text("Your account has its own preferences. Guest choices stay on this device.")
        }
        NavigationLink("Your data") { DataUseView() }
      }
      .navigationTitle("Rocks account")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }.disabled(account.busy)
        }
      }
      .interactiveDismissDisabled(account.busy)
    }
  }

  private var valid: Bool {
    handle.wholeMatch(of: /[a-zA-Z0-9_]{3,24}/) != nil && (12...128).contains(password.count)
  }

  private func submit() async {
    message = nil
    do {
      try await account.signIn(handle: handle, password: password, registering: create)
      dismiss()
    } catch is URLError {
      message = "The Rocks service is unavailable. Check your connection and try again."
    } catch {
      message = error.localizedDescription
    }
  }
}
