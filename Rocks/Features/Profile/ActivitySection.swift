import RocksCore
import SwiftUI

struct ActivitySection: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(SocialStore.self) private var social
  @State private var mine = false
  let handle: String

  var body: some View {
    Section {
      Picker("Posts", selection: $mine) {
        Text("Friends").tag(false)
        Text("My reposts").tag(true)
      }
      .pickerStyle(.segmented)

      if let error = social.error {
        Text(error).foregroundStyle(Palette.coral)
      }
      if let activity = social.activity {
        let posts = activity.posts.filter { ($0.author == handle) == mine }
        if posts.isEmpty {
          Text(placeholder).font(.subheadline).foregroundStyle(Palette.quiet)
            .padding(.vertical, 6)
        }
        ForEach(posts) { post in
          if let show = library.concerts.first(where: { $0.id == post.concertID }) {
            PostCard(post: post, show: show, viewer: handle)
          }
        }
      } else if social.busy {
        ProgressView("Loading posts")
      }
    }
  }

  private var placeholder: String {
    if mine { return "Repost a show from its details to invite friends." }
    if social.activity?.friends.isEmpty == true {
      return "Add a friend to see which shows they’re interested in."
    }
    return "No upcoming shows from friends yet."
  }
}
