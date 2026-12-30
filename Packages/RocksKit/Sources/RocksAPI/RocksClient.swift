import Foundation
import RocksCore
import Transport

/// A client for the versioned Rocks API with no cookie or disk cache.
public struct RocksClient: Sendable {
  private let baseURL: URL
  private let send: @Sendable (URLRequest) async throws -> (Data, URLResponse)

  /// Routes requests to the versioned API at the supplied origin.
  public init(origin: ServiceOrigin) {
    let transport = PrivateTransport()
    self.init(origin: origin, send: transport.send)
  }

  init(
    origin: ServiceOrigin,
    send: @escaping @Sendable (URLRequest) async throws -> (Data, URLResponse)
  ) {
    baseURL = origin.url.appending(path: "v1")
    self.send = send
  }

  func request(
    _ method: String, _ path: String, session: RocksSession? = nil, body: Data? = nil
  ) async throws -> Data {
    var request = URLRequest(url: baseURL.appending(path: path))
    request.httpMethod = method
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    if let body {
      request.httpBody = body
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    if let session {
      request.setValue("Bearer \(session.token)", forHTTPHeaderField: "Authorization")
    }
    let (data, response) = try await send(request)
    guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
    guard (200..<300).contains(http.statusCode) else {
      throw ServiceError(status: http.statusCode, data: data)
    }
    return data
  }

  /// Fetches the public calendar without sending account credentials.
  public func concerts() async throws -> [Concert] {
    let data = try await request("GET", "concerts")
    return try Schedule.decode(data)
  }

  /// Creates an account when `registering` is true and returns a new session either way.
  public func signIn(handle: String, password: String, registering: Bool) async throws
    -> RocksSession
  {
    let body = try JSONEncoder().encode(["handle": handle, "password": password])
    let data = try await request("POST", registering ? "accounts" : "sessions", body: body)
    return try JSONDecoder().decode(RocksSession.self, from: data)
  }

  /// Revokes only the supplied session, leaving other signed-in devices alone.
  public func signOut(_ session: RocksSession) async throws {
    _ = try await request("DELETE", "sessions/current", session: session)
  }

  /// Verifies the password before permanently removing the account and its sessions.
  public func delete(_ session: RocksSession, password: String) async throws {
    let body = try JSONEncoder().encode(["password": password])
    _ = try await request("DELETE", "me", session: session, body: body)
  }
}
