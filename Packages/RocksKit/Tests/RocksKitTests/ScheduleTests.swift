import Foundation
import RocksCore
import Testing

struct ScheduleTests {
  let show = """
    {
      "id":"show", "headliner":"Aster", "openers":["Lumen"],
      "kind":"concert", "genre":"Folk", "startsAt":"2027-02-01T04:00:00Z",
      "ticketURL":"https://example.org/show", "soldOut":false,
      "venue":{"name":"Harbor","city":"Oakland","address":"1 Main Street",
               "timeZone":"America/Los_Angeles"}
    }
    """

  @Test func venueTimeAndSupportingArtists() throws {
    let data = Data("[\(show)]".utf8)
    let concert = try #require(Schedule.decode(data, after: .distantPast).first)
    let localDay = concert.localDate(.dateTime.locale(Locale(identifier: "en_US")).day())
    #expect(localDay == "31")
    #expect(concert.matches("LUMEN"))
    #expect(concert.matches("Oakland"))
    #expect(concert.matches("   "))
    #expect(!concert.matches("Unknown"))
    #expect(concert.officialPage?.host() == "example.org")
    #expect(concert.minimumAge == nil)
    #expect(concert.doorsTime == nil)
    #expect(try Schedule.decode(data, after: concert.startsAt).isEmpty)
  }

  @Test func distinguishesAdmissionFromShowTime() throws {
    let data = show.replacingOccurrences(
      of: #""soldOut":false"#,
      with: #""soldOut":false, "doorsAt":"2027-02-01T03:00:00Z", "minimumAge":18"#)
    let concert = try #require(Schedule.decode(Data("[\(data)]".utf8), after: .distantPast).first)
    #expect(concert.minimumAge == 18)
    let admission = try #require(concert.doorsAt)
    #expect(concert.startsAt.timeIntervalSince(admission) == 3600)
    var style = Date.FormatStyle.dateTime.hour().minute()
    style.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
    #expect(concert.doorsTime == admission.formatted(style))
  }

  @Test func rejectsDuplicateIDsAndUnsafeLinks() throws {
    #expect(throws: DecodingError.self) {
      try Schedule.decode(Data("[\(show),\(show)]".utf8), after: .distantPast)
    }
    let unsafe = show.replacingOccurrences(of: "https://", with: "file://")
    let result = try Schedule.decode(Data("[\(unsafe)]".utf8), after: .distantPast)
    #expect(result.first?.officialPage == nil)
  }

  @Test func likingAnOpenerDoesNotChangeTheAreaFilter() throws {
    let data = Data("[\(show)]".utf8)
    let concert = try #require(Schedule.decode(data, after: .distantPast).first)
    var preferences = Preferences()
    preferences.areas = ["Sacramento"]
    preferences.decide(on: "Lumen", like: true)
    preferences.decide(on: "Lumen", like: true)
    #expect(preferences.likedArtists == ["Lumen"])
    #expect(preferences.knows(concert))
    #expect(!preferences.includes(concert))
    preferences.decide(on: "Lumen", like: false)
    #expect(!preferences.knows(concert))
    #expect(preferences.passedArtists == ["Lumen"])
    preferences.decide(on: "Lumen", like: nil)
    #expect(preferences.passedArtists.isEmpty)
  }
}
