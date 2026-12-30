import Foundation

/// An ephemeral session for credentials that must stay on the requested origin.
package struct PrivateTransport: Sendable {
  private let session: URLSession

  package init() {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpShouldSetCookies = false
    configuration.urlCache = nil
    configuration.urlCredentialStorage = nil
    configuration.timeoutIntervalForRequest = 12
    session = URLSession(configuration: configuration)
  }

  package func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
    try await session.data(for: request, delegate: RejectRedirects())
  }
}
