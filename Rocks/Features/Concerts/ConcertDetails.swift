import RocksCore
import SwiftUI

struct ConcertDetails: View {
  @Environment(\.dismiss) private var dismiss
  let show: Concert

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          PosterArt(artist: show.headliner)
            .frame(height: 158).clipShape(.rect(cornerRadius: 16))
          title
          Divider()
          VStack(alignment: .leading, spacing: 6) {
            Label(show.dateAndTime, systemImage: "calendar")
            admission
            Label("\(show.venue.name) · \(show.venue.city)", systemImage: "mappin.and.ellipse")
            CopyAddressButton(address: show.venue.address)
          }
          .font(.body.weight(.medium))
          tickets
          RepostButton(show: show)
        }
        .padding(20)
      }
      .background(Palette.ink)
      .navigationTitle("Show details")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          Button("Close", systemImage: "xmark") { dismiss() }
        }
        ToolbarItem(placement: .topBarTrailing) { SaveShowButton(show: show) }
      }
    }
  }

  private var admission: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: 14) { entryTerms }
      VStack(alignment: .leading, spacing: 6) { entryTerms }
    }
    .foregroundStyle(Palette.quiet)
    .font(.subheadline)
  }

  @ViewBuilder
  private var entryTerms: some View {
    if let time = show.doorsTime {
      Label("Doors at \(time)", systemImage: "door.left.hand.open")
    }
    if let age = show.minimumAge, age >= 0 {
      Text(age == 0 ? "All ages" : "Ages \(age)+")
    }
  }

  private var title: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text("\(show.kind.rawValue.capitalized)  ·  \(show.genre)")
        .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.lime)
      Text(show.headliner).font(.largeTitle.bold())
      if !show.openers.isEmpty {
        Text("With \(show.openers.joined(separator: ", "))").foregroundStyle(Palette.quiet)
      }
    }
  }

  @ViewBuilder
  private var tickets: some View {
    if let page = show.officialPage {
      Link(destination: page) {
        HStack {
          Text(show.soldOut ? "Sold out · Check availability" : "Official tickets")
          Spacer()
          Image(systemName: "arrow.up.right")
        }
        .font(.headline)
        .foregroundStyle(Palette.ink)
        .padding()
        .background(Palette.lime, in: .rect(cornerRadius: 14))
      }
      Text("Opens \(page.host() ?? "the organizer’s page") in your browser.")
        .font(.footnote).foregroundStyle(Palette.quiet)
    }
  }
}
