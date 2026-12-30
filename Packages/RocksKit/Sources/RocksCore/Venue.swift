import Foundation

/// A venue's civil time zone determines the date printed on its tickets.
public struct Venue: Codable, Hashable, Sendable {
  /// The public name on the ticket, which may differ from the building name.
  public let name: String
  /// The city used when filtering a listener’s concert areas.
  public let city: String
  /// A complete, copyable street address including the city.
  public let address: String
  /// The IANA identifier used to resolve local time and daylight saving transitions.
  public let timeZone: String
}
