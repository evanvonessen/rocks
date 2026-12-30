import Foundation

/// A service rejection with a message safe to present to the listener.
public struct ServiceError: LocalizedError, Sendable {
  /// The HTTP response code used to distinguish expired sessions from version conflicts.
  public let status: Int
  /// The service’s public explanation, with a fallback for an unreadable response.
  public let errorDescription: String?

  init(status: Int, data: Data) {
    self.status = status
    let message = try? JSONDecoder().decode([String: String].self, from: data)
    errorDescription = message?["detail"] ?? "Rocks couldn’t complete that request."
  }
}
