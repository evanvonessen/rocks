import Foundation

/// One performance with a distinct identifier for each tour stop.
public struct Concert: Codable, Hashable, Identifiable, Sendable {
  public let id: String
  public let headliner: String
  public let openers: [String]
  public let startsAt: Date
  public let doorsAt: Date?
  /// Zero means all ages and nil means the organizer hasn't specified a policy.
  public let minimumAge: Int?
  public let venue: Venue
  public let kind: ConcertKind
  public let genre: String
  public let ticketURL: URL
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

  public func matches(_ text: String) -> Bool {
    let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let fields = [headliner, venue.name, venue.city, genre, kind.rawValue] + openers
    return query.isEmpty || fields.contains { $0.localizedStandardContains(query) }
  }
}
