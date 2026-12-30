import Foundation

/// A venue's civil time zone determines the date printed on its tickets.
public struct Venue: Codable, Hashable, Sendable {
  public let name: String
  public let city: String
  public let address: String
  public let timeZone: String
}
