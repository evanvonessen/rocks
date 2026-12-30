import Foundation
import Observation
import RocksAPI
import RocksCore

@MainActor
@Observable
final class SocialStore {
  private var account: AccountStore?
  private(set) var activity: FriendActivity?
  private(set) var busy = false
  private(set) var error: String?

  func connect(_ account: AccountStore) async {
    self.account = account
    activity = nil
    error = nil
    busy = false
    await refresh()
  }

  func refresh() async {
    await update { _, _ in }
  }

  func friend(_ handle: String, add: Bool) async {
    await update { client, session in
      try await client.friend(handle, add: add, session: session)
    }
  }

  func share(_ show: Concert, enabled: Bool) async {
    await update { client, session in
      try await client.share(show.id, enabled: enabled, session: session)
    }
  }

  func attend(_ post: ConcertPost, joining: Bool) async {
    await update { client, session in
      try await client.attend(post, joining: joining, session: session)
    }
  }

  func block(_ handle: String, enabled: Bool) async {
    await update { client, session in
      try await client.block(handle, enabled: enabled, session: session)
    }
  }

  func report(_ handle: String, reason: ReportReason) async -> Bool {
    await update { client, session in
      try await client.report(handle, reason: reason, session: session)
    }
  }

  @discardableResult
  private func update(_ change: (RocksClient, RocksSession) async throws -> Void) async -> Bool {
    guard let account, let client = account.client, let session = account.session, !busy else {
      return false
    }
    busy = true
    error = nil
    defer {
      if session.token == account.session?.token { busy = false }
    }
    do {
      try await change(client, session)
      let latest = try await client.activity(session)
      guard session.token == account.session?.token else { return false }
      activity = latest
      return true
    } catch {
      guard session.token == account.session?.token, !Task.isCancelled else { return false }
      if let rejection = error as? ServiceError {
        if rejection.status == 401 { account.forget() }
        self.error = rejection.errorDescription
      } else {
        self.error = "Couldn’t refresh friend activity. Pull down to try again."
      }
      return false
    }
  }
}
