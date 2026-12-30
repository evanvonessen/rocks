/// An opaque, revocable sign-in token for one Rocks account.
public struct RocksSession: Codable, Sendable {
  /// The canonical account name without a leading @ sign.
  public let handle: String
  /// A bearer credential for this session only, intended for device-bound storage.
  public let token: String
}
