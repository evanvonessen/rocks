import SwiftUI
import UIKit

struct CopyAddressButton: View {
  let address: String
  @State private var copied = false

  var body: some View {
    Button {
      UIPasteboard.general.string = address
      copied = true
    } label: {
      HStack(spacing: 8) {
        Text(address).multilineTextAlignment(.leading)
        Spacer()
        Image(systemName: copied ? "checkmark" : "doc.on.doc")
      }
      .font(.subheadline)
      .foregroundStyle(copied ? Palette.lime : Palette.quiet)
      .frame(minHeight: 44)
      .contentShape(.rect)
    }
    .accessibilityLabel(copied ? "Address copied" : "Copy address")
    .accessibilityValue(address)
    .sensoryFeedback(.success, trigger: copied)
  }
}
