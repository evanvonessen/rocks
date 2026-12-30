import Foundation

/// One performance with a distinct identifier for each tour stop.
public struct Concert: Codable, Hashable, Identifiable, Sendable {
  public let id: String
  public let headliner: String
  public let openers: [String]
  public let startsAt: Date
  public let venue: Venue
  public let kind: ConcertKind
  public let genre: String
  public let ticketURL: URL
  public let soldOut: Bool

  /// Returns a date in the venue's time zone, even when the listener is traveling.
  public func localDate(_ style: Date.FormatStyle) -> String {
    var local = style
    if let zone = TimeZone(identifier: venue.timeZone) {
      local.timeZone = zone
    }
    return startsAt.formatted(local)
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
