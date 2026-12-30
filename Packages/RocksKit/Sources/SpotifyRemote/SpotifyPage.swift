/// Spotify can leave gaps where items aren’t available in the listener’s market.
struct SpotifyPage<Element: Decodable>: Decodable {
  let items: [Element?]
}
