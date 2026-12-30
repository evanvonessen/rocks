import SwiftUI

struct MusicLink: View {
  let artist: String

  private var destination: URL? {
    var parts = URLComponents()
    parts.scheme = "https"
    parts.host = "open.spotify.com"
    parts.path = "/search/\(artist)/artists"
    return parts.url
  }

  var body: some View {
    if let destination {
      Link(destination: destination) {
        Label("Open in Spotify", systemImage: "arrow.up.right")
          .font(.subheadline.weight(.semibold))
          .frame(minHeight: 44)
      }
      .foregroundStyle(.white)
    }
  }
}
