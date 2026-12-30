/// An opaque, revocable sign-in token for one Rocks account.
public struct RocksSession: Codable, Sendable {
  public let handle: String
  public let token: String
}
