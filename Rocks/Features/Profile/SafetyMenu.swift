import RocksCore
import SwiftUI

struct SafetyMenu: View {
  @Environment(SocialStore.self) private var social
  @State private var blocking = false
  @State private var reporting = false
  @State private var sent = false
  let handle: String

  var body: some View {
    Menu {
      Button("Report account", systemImage: "flag") { reporting = true }
      Button("Block account", systemImage: "hand.raised", role: .destructive) { blocking = true }
    } label: {
      Image(systemName: "ellipsis.circle")
        .font(.title3)
        .frame(minWidth: 44, minHeight: 44)
    }
    .accessibilityLabel("Options for @\(handle)")
    .disabled(social.busy)
    .confirmationDialog(
      "Block @\(handle)?", isPresented: $blocking, titleVisibility: .visible
    ) {
      Button("Block", role: .destructive) {
        Task { await social.block(handle, enabled: true) }
      }
    } message: {
      Text("This removes shared plans and stops friend requests in both directions.")
    }
    .confirmationDialog(
      "Report @\(handle)", isPresented: $reporting, titleVisibility: .visible
    ) {
      Button("Spam") { report(.spam) }
      Button("Harassment") { report(.harassment) }
      Button("Impersonation") { report(.impersonation) }
      Button("Inappropriate handle") { report(.handle) }
    } message: {
      Text("Choose a reason to send a private report to Rocks with both account handles.")
    }
    .alert("Report received", isPresented: $sent) {
      Button("OK") {}
    } message: {
      Text("You can also block this account from the same menu.")
    }
  }

  private func report(_ reason: ReportReason) {
    Task { sent = await social.report(handle, reason: reason) }
  }
}
