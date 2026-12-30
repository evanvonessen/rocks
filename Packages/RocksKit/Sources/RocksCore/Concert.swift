import Foundation

/// One performance with a distinct identifier for each tour stop.
public struct Concert: Codable, Hashable, Identifiable, Sendable {
  /// The show key shared by the calendar, bookmarks and reposts.
  public let id: String
  /// The artist billed first, preserving the organizer’s spelling.
  public let headliner: String
  /// Supporting acts in billing order, which can differ from stage order.
  public let openers: [String]
  /// The announced performance time, independent of the device time zone.
  public let startsAt: Date
  /// The first advertised entry time, if the organizer published one.
  public let doorsAt: Date?
  /// Zero means all ages and nil means the organizer hasn't specified a policy.
  public let minimumAge: Int?
  /// The location whose time zone applies to both entry and show times.
  public let venue: Venue
  /// The event format used when browsing or searching the calendar.
  public let kind: ConcertKind
  /// The musical style assigned to this listing, which can vary between tours.
  public let genre: String
  /// The raw ticket link, which callers should open through `officialPage`.
  public let ticketURL: URL
  /// The last published availability, which may change on the organizer’s site.
  public let soldOut: Bool

  /// Returns a date in the venue's time zone, even when the listener is traveling.
  public func localDate(_ style: Date.FormatStyle) -> String {
    format(startsAt, as: style)
  }

  /// Include the previous date when admission starts before midnight for a late show.
  public var doorsTime: String? {
    guard let doorsAt, doorsAt <= startsAt else { return nil }
    var calendar = Calendar(identifier: .gregorian)
    if let zone = TimeZone(identifier: venue.timeZone) { calendar.timeZone = zone }
    let time = Date.FormatStyle.dateTime.hour().minute()
    let sameDay = calendar.isDate(doorsAt, inSameDayAs: startsAt)
    return format(doorsAt, as: sameDay ? time : time.month(.abbreviated).day())
  }

  private func format(_ date: Date, as style: Date.FormatStyle) -> String {
    var local = style
    if let zone = TimeZone(identifier: venue.timeZone) {
      local.timeZone = zone
    }
    return date.formatted(local)
  }

  /// The show date and time formatted for the venue using the listener’s locale.
  public var dateAndTime: String {
    localDate(.dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
  }

  /// Rejects links with embedded credentials and custom schemes.
  public var officialPage: URL? {
    guard ticketURL.scheme == "https", ticketURL.host() != nil,
      ticketURL.user == nil, ticketURL.password == nil
    else { return nil }
    return ticketURL
  }

  /// Searches the bill, venue, city, genre and format, treating a blank query as a match.
  public func matches(_ text: String) -> Bool {
    let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let fields = [headliner, venue.name, venue.city, genre, kind.rawValue] + openers
    return query.isEmpty || fields.contains { $0.localizedStandardContains(query) }
  }
}
