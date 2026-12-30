import RocksCore
import SwiftUI

struct FriendsView: View {
  @Environment(SocialStore.self) private var social
  @State private var input = ""
  @State private var removing: String?

  var body: some View {
    List {
      invitation
      if let error = social.error {
        Text(error).foregroundStyle(Palette.coral)
      }
      if let activity = social.activity {
        requests(activity)
        Section("Friends") {
          if activity.friends.isEmpty {
            Text("Invite someone to see the shows they repost.").foregroundStyle(Palette.quiet)
          }
          ForEach(activity.friends, id: \.self) { person in
            HStack {
              Text("@\(person)")
              Spacer()
              Button("Remove", role: .destructive) { removing = person }
              SafetyMenu(handle: person)
            }
          }
        }
        if let blocked = activity.blocked, !blocked.isEmpty {
          Section("Blocked") {
            ForEach(blocked, id: \.self) { person in
              HStack {
                Text("@\(person)")
                Spacer()
                Button("Unblock") { Task { await social.block(person, enabled: false) } }
              }
            }
          }
        }
      }
    }
    .buttonStyle(.borderless)
    .disabled(social.busy)
    .refreshable { await social.refresh() }
    .navigationTitle("Friends")
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
    .confirmationDialog(
      "Remove @\(removing ?? "")?",
      isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
      titleVisibility: .visible, presenting: removing
    ) { person in
      Button("Remove friend", role: .destructive) {
        Task { await social.friend(person, add: false) }
      }
    } message: { _ in
      Text("You’ll stop seeing each other’s posts and shared plans.")
    }
  }

  private var handle: String {
    let name = input.trimmingCharacters(in: .whitespacesAndNewlines)
    return (name.hasPrefix("@") ? String(name.dropFirst()) : name).lowercased()
  }

  private var invitation: some View {
    Section {
      TextField("Friend’s handle", text: $input)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
      Button("Send friend request") {
        let person = handle
        Task {
          await social.friend(person, add: true)
          if social.error == nil { input = "" }
        }
      }
      .disabled(handle.wholeMatch(of: /[a-z0-9_]{3,24}/) == nil)
    } footer: {
      Text("Only friends can see your reposts. Your likes and saved shows stay private.")
    }
  }

  @ViewBuilder
  private func requests(_ activity: FriendActivity) -> some View {
    if !activity.incoming.isEmpty {
      Section("Requests") {
        ForEach(activity.incoming, id: \.self) { person in
          request(from: person)
        }
      }
    }
    if !activity.outgoing.isEmpty {
      Section("Sent") {
        ForEach(activity.outgoing, id: \.self) { person in
          HStack {
            Text("@\(person)")
            Spacer()
            Button("Cancel request") { Task { await social.friend(person, add: false) } }
          }
        }
      }
    }
  }

  private func request(from person: String) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("@\(person)")
        Spacer()
        SafetyMenu(handle: person)
      }
      HStack(spacing: 24) {
        Button("Accept") { Task { await social.friend(person, add: true) } }
        Button("Decline", role: .destructive) {
          Task { await social.friend(person, add: false) }
        }
      }
    }
    .padding(.vertical, 6)
  }
}
