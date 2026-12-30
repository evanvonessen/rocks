# Rocks

The iPhone app displays concert listings and records the listener’s choices. A versioned
HTTP service owns accounts, access control, catalog updates and recommendation order.
A web client can use the same contract.

## Dependencies

| Target | Responsibility | May depend on |
| --- | --- | --- |
| RocksCore | Values and rules shared across features | Foundation |
| Transport | Ephemeral requests and redirect policy | Foundation |
| RocksAPI | HTTP requests, responses and service errors | RocksCore, Transport, Foundation |
| SpotifyRemote | Spotify authorization and remote controls | Transport, CryptoKit, Foundation |
| Rocks | SwiftUI screens, navigation and secure storage | RocksCore, RocksAPI, SpotifyRemote, system frameworks |
| RocksUITests | User-visible behavior | XCTest |

Feature views receive state and send actions. Keep transport and platform services out of
feature folders. Keep the primary declaration in a file of the same name. Extract behavior
when it has a separate reason to change. An extension is useful for a focused conformance,
not a way to hide a growing type.

Spotify authorization is separate from the Rocks session. Streaming credentials and listening
data stay off the Rocks service. The service accepts explicit Rocks choices for discovery.

## Changing behavior

Add a regression test that fails for the original problem. Keep the fix and the test together.
Document public APIs with a one-sentence `///` summary. Explain units, privacy boundaries,
side effects and failure behavior when a name alone cannot describe the contract. Use `//`
for reasons a future edit could miss. Follow the [Google Swift style guide](https://google.github.io/swift/)
and [review guidance](https://google.github.io/eng-practices/review/reviewer/looking-for).

Before a release, check frequently changed files for repeated decisions and review unresolved
defects. Record any deferred fix with its impact and a test that would close it.
