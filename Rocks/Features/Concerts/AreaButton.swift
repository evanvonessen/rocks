import SwiftUI

struct AreaButton: View {
  @Environment(ShowLibrary.self) private var library

  var body: some View {
    Button {
      library.choosingAreas = true
    } label: {
      HStack(spacing: 5) {
        Image(systemName: "location.fill").font(.caption)
        Text(label).lineLimit(1).minimumScaleFactor(0.8)
        Image(systemName: "chevron.down").font(.caption2.weight(.bold))
      }
      .font(.subheadline.weight(.semibold))
      .frame(minHeight: 44)
    }
    .accessibilityLabel("Concert areas")
    .accessibilityValue(label)
  }

  private var label: String {
    let cities = library.preferences.areas
    if cities.isEmpty { return "All areas" }
    return cities.count == 1 ? cities.first ?? "All areas" : "\(cities.count) cities"
  }
}
