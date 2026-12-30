import RocksCore
import SwiftUI

struct PostCard: View {
  @Environment(SocialStore.self) private var social
  let post: ConcertPost
  let show: Concert
  let viewer: String

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Label("@\(post.author)", systemImage: "arrow.2.squarepath")
          .font(.subheadline.bold()).foregroundStyle(Palette.quiet)
        Spacer()
        if post.author != viewer { SafetyMenu(handle: post.author) }
      }
      ConcertRow(show: show)
      if post.author == viewer {
        if !post.companions.isEmpty {
          let names = post.companions.map { "@\($0)" }.joined(separator: ", ")
          Text("Would go with you · \(names)").font(.subheadline.weight(.medium))
        }
        Button("Remove repost") {
          Task { await social.share(show, enabled: false) }
        }
        .buttonStyle(.borderless)
        .disabled(social.busy)
        .frame(minHeight: 44)
      } else {
        let joining = post.companions.contains(viewer)
        Button {
          Task { await social.attend(post, joining: !joining) }
        } label: {
          Label(
            joining ? "You’re in" : "I’d go with you",
            systemImage: joining ? "checkmark.circle.fill" : "person.2"
          )
          .frame(maxWidth: .infinity, minHeight: 36)
        }
        .buttonStyle(.bordered)
        .disabled(social.busy)
        if joining {
          Text("You told @\(post.author) you’d go. Tap again to undo.").font(.footnote)
            .foregroundStyle(Palette.quiet)
        }
      }
    }
    .padding(.vertical, 10)
  }
}
