import Foundation

/// An HTTPS service origin with a loopback exception for local development.
public struct ServiceOrigin: Sendable {
  public let url: URL

  public init?(_ address: String) {
    guard let parts = URLComponents(string: address),
      let host = parts.host, !host.isEmpty,
      parts.scheme == "https" || (parts.scheme == "http" && host == "127.0.0.1"),
      parts.path.isEmpty || parts.path == "/",
      parts.user == nil, parts.password == nil, parts.query == nil, parts.fragment == nil,
      let url = parts.url
    else { return nil }
    self.url = url
  }
}
