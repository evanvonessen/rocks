import SwiftUI

struct SpotifyLogo: View {
  var body: some View {
    Image("SpotifyWordmark")
      .resizable()
      .scaledToFit()
      .frame(width: 102)
      .accessibilityLabel("Spotify")
  }
}
