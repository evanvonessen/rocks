import RocksCore
import SwiftUI

struct ProfileView: View {
  @Environment(AccountStore.self) private var account
  @Environment(SocialStore.self) private var social
  @State private var showingLogin = false
  @State private var showingSettings = false

  var body: some View {
    NavigationStack {
      List {
        if let session = account.session {
          Section {
            Label("@\(session.handle)", systemImage: "person.crop.circle.fill")
              .font(.title3.bold())
            NavigationLink {
              FriendsView()
            } label: {
              Label("Manage friends", systemImage: "person.2")
            }
            .badge(social.activity?.incoming.count ?? 0)
          }
          ActivitySection(handle: session.handle)
            .id(session.handle)
        } else {
          guest
          ProfilePreferences()
        }
      }
      .scrollContentBackground(.hidden)
      .background(Palette.ink)
      .navigationTitle("Profile")
      .refreshable { await social.refresh() }
      .toolbar {
        if account.session != nil {
          ToolbarItem(placement: .topBarTrailing) {
            Button("Account settings", systemImage: "gearshape") { showingSettings = true }
          }
        }
      }
      .navigationDestination(isPresented: $showingSettings) { AccountSettingsView() }
      .onChange(of: account.session?.handle) { showingSettings = false }
      .sheet(isPresented: $showingLogin) { AccountForm() }
    }
  }

  private var guest: some View {
    Section {
      if account.client != nil {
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
      Text("Guest choices stay on this device.")
    }
  }
}
