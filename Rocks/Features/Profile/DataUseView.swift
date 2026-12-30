import SwiftUI

struct DataUseView: View {
  var body: some View {
    List {
      Section("On this iPhone") {
        Text(
          "As a guest, your likes, passes, saved concerts and selected cities stay on this device.")
        Text("You choose cities yourself. Rocks doesn’t request your location or address book.")
      }

      Section("With a Rocks account") {
        Text(
          """
          Rocks stores your handle, a password verifier, your choices and your connections on \
          the service. Your concert suggestions use your choices on Rocks.
          """
        )
        Text(
          """
          Only mutual friends can see your reposts. When you offer to join someone, only they \
          see your response.
          """
        )
        Text(
          """
          A report sends the selected category and both handles to Rocks. Blocking someone \
          removes shared plans and prevents new requests.
          """
        )
        Text(
          """
          To remove your account and its data, open Profile, then Account settings and Delete \
          account.
          """
        )
      }

      Section("Spotify") {
        Text(
          """
          When connected, Listen sends the displayed artist’s name to Spotify to find songs. The \
          Spotify connection is stored in this iPhone’s Keychain.
          """
        )
        Text(
          """
          Library browsing is optional. Your Spotify library and playback history are never sent \
          to the Rocks service. Disconnect in Spotify settings inside Rocks.
          """
        )
        if let policy = URL(string: "https://www.spotify.com/legal/privacy-policy/") {
          Link("Spotify privacy policy", destination: policy)
        }
      }

      Section("Tickets") {
        Text(
          """
          Ticket links open the organizer’s website. That site handles purchases under its own \
          terms.
          """
        )
      }
    }
    .scrollContentBackground(.hidden)
    .background(Palette.ink)
    .navigationTitle("Your data")
    .navigationBarTitleDisplayMode(.inline)
  }
}
