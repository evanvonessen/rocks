import Foundation
import RocksCore

/// A client for the versioned Rocks API with no cookie or disk cache.
public struct RocksClient: Sendable {
  private let baseURL: URL
  private let send: @Sendable (URLRequest) async throws -> (Data, URLResponse)

  public init(origin: ServiceOrigin) {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpShouldSetCookies = false
    configuration.urlCache = nil
    configuration.timeoutIntervalForRequest = 12
    let session = URLSession(configuration: configuration)
    self.init(origin: origin) { try await session.data(for: $0, delegate: RejectRedirects()) }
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

  public func concerts() async throws -> [Concert] {
    let data = try await request("GET", "concerts")
    return try Schedule.decode(data)
  }

  public func signIn(handle: String, password: String, registering: Bool) async throws
    -> RocksSession
  {
    let body = try JSONEncoder().encode(["handle": handle, "password": password])
    let data = try await request("POST", registering ? "accounts" : "sessions", body: body)
    return try JSONDecoder().decode(RocksSession.self, from: data)
  }

  public func signOut(_ session: RocksSession) async throws {
    _ = try await request("DELETE", "sessions/current", session: session)
  }

  public func delete(_ session: RocksSession, password: String) async throws {
    let body = try JSONEncoder().encode(["password": password])
    _ = try await request("DELETE", "me", session: session, body: body)
  }
}
