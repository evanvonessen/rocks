import Foundation
import Observation
import RocksAPI
import RocksCore

@MainActor
@Observable
final class AccountStore {
  let client: RocksClient?
  private let credential: KeychainItem?
  private(set) var session: RocksSession?
  private(set) var busy = false
  var error: String?

  init(origin: ServiceOrigin? = AppConfiguration.service) {
    client = origin.map(RocksClient.init(origin:))
    credential = origin.map { KeychainItem(account: AppConfiguration.keychainAccount(for: $0.url)) }
    do {
      session = try credential?.read(RocksSession.self)
    } catch {
      self.error = "The saved sign-in is unavailable. Unlock this iPhone and try again."
    }
  }

  func signIn(handle: String, password: String, registering: Bool) async throws {
    guard let client, let credential, !busy else { throw URLError(.cannotConnectToHost) }
    busy = true
    defer { busy = false }
    let result = try await client.signIn(
      handle: handle, password: password, registering: registering)
    do {
      try credential.write(result)
    } catch {
      try? await client.signOut(result)
      throw error
    }
    error = nil
    session = result
  }

  func signOut() async {
    guard let session, let client, !busy else { return }
    busy = true
    defer { busy = false }
    do {
      try await client.signOut(session)
    } catch let response as ServiceError where response.status == 401 {
      // An expired session no longer needs revocation.
    } catch {
      self.error = "Signed out locally. The server couldn’t confirm revocation."
    }
    forget()
  }

  func delete(password: String) async throws {
    guard let session, let client, !busy else { throw URLError(.cannotConnectToHost) }
    busy = true
    defer { busy = false }
    try await client.delete(session, password: password)
    forget()
  }

  func forget() {
    session = nil
    do {
      try credential?.remove()
    } catch {
      self.error = "The saved sign-in couldn’t be removed from Keychain."
    }
  }
}
