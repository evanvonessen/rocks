import Foundation
import RocksCore
import Testing

struct LineupTests {
  @Test func oneCardPerArtistAndAllTourDatesInTheCalendar() throws {
    let shows = try concerts()
    let lineup = Lineup.local(shows, preferences: Preferences())
    #expect(lineup.recommended.count == 3)
    #expect(lineup.listeningQueue.map(\.headliner) == ["Calla", "Laurel"])
  }

  @Test func travelIsOptInAndPassesHideOnlySuggestions() throws {
    let shows = try concerts()
    var choices = Preferences()
    choices.areas = ["Oakland"]
    choices.decide(on: "Calla", like: true)
    #expect(Lineup.local(shows, preferences: choices).recommended.map(\.id) == ["2"])
    choices.allowTravel = true
    #expect(Lineup.local(shows, preferences: choices).recommended.map(\.id) == ["1", "3", "2"])
    choices.decide(on: "Laurel", like: false)
    #expect(Lineup.local(shows, preferences: choices).newArtists.isEmpty)
    #expect(shows.filter(choices.includes).map(\.id) == ["2"])
  }

  private func concerts() throws -> [Concert] {
    let stops = [("1", "Calla", "Sacramento"), ("2", "Laurel", "Oakland"), ("3", "Calla", "SF")]
    let rows = stops.map { identifier, artist, city in
      """
      {
        "id":"\(identifier)", "headliner":"\(artist)", "genre":"Pop", "openers":[],
        "startsAt":"2030-03-30T20:00:00Z", "kind":"concert", "soldOut":false,
        "venue":{"name":"Harbor", "address":"1 Bay St", "city":"\(city)",
                 "timeZone":"America/Los_Angeles"},
        "ticketURL":"https://example.org/tickets"
      }
      """
    }
    return try Schedule.decode(Data("[\(rows.joined(separator: ","))]".utf8), after: .distantPast)
  }
}
