import Foundation
import RocksCore
import Testing

struct ArtistSelectionTests {
  @Test func includesOpenersAndPreservesOtherEdits() throws {
    let json = """
      [{
        "id":"1", "headliner":"Fern", "openers":["Rose","Rose"], "genre":"Folk",
        "startsAt":"2030-03-30T20:00:00Z", "kind":"concert", "soldOut":false,
        "venue":{"name":"Harbor","address":"1 Bay St","city":"Oakland",
                 "timeZone":"America/Los_Angeles"},
        "ticketURL":"https://example.org/tickets"
      }]
      """
    let shows = try Schedule.decode(Data(json.utf8), after: .distantPast)
    var preferences = Preferences()
    preferences.decide(on: "August", like: true)
    preferences.decide(on: "Rose", like: false)
    var selection = ArtistSelection(shows: shows, preferences: preferences)
    #expect(selection.artists == ["August", "Fern", "Rose"])
    selection.toggle("Rose")
    selection.toggle("August")
    preferences.decide(on: "Violet", like: true)
    selection.apply(to: &preferences)
    #expect(preferences.likedArtists == ["Rose", "Violet"])
    #expect(preferences.passedArtists.isEmpty)
    #expect(preferences.knows(try #require(shows.first)))
  }
}
