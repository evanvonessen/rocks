import SwiftUI

struct DiscoveryPrompts: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(\.dynamicTypeSize) private var typeSize

  var body: some View {
    let preferences = library.preferences
    let cities = preferences.areas.isEmpty
    let artists = preferences.likedArtists.isEmpty
    if cities || artists {
      let layout =
        typeSize.isAccessibilitySize
        ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
      layout {
        if cities {
          prompt("Choose cities", image: "mappin.and.ellipse") { library.choosingAreas = true }
        }
        if artists {
          prompt("Pick artists", image: "heart") { library.choosingArtists = true }
        }
      }
      .padding(.top, 14)
    }
  }

  private func prompt(_ title: String, image: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: 8) {
        Image(systemName: image).foregroundStyle(Palette.lime)
        Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
      }
      .padding(.horizontal, 10)
      .frame(maxWidth: .infinity, minHeight: 52)
      .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.18)))
      .contentShape(.rect)
    }
  }
}
