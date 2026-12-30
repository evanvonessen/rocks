import SwiftUI

struct RocksLogo: View {
  var body: some View {
    HStack(spacing: 5) {
      HStack(alignment: .center, spacing: 3) {
        ForEach([14, 25, 32, 21, 12], id: \.self) { height in
          Capsule().frame(width: 4, height: CGFloat(height))
        }
      }
      .foregroundStyle(Palette.lime)
      .rotationEffect(.degrees(13))
      .padding(.trailing, 4)
      Text("Rocks")
        .font(.system(size: 35, weight: .black))
        .tracking(-1.7)
        .italic()
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Rocks")
  }
}
