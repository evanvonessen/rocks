import RocksAPI
import RocksCore
import Testing

struct ServiceOriginTests {
  @Test func availableConcertFormats() {
    #expect(ConcertKind(rawValue: "festival") == .festival)
    #expect(ConcertKind(rawValue: "unlisted") == nil)
  }

  @Test(arguments: ["http://127.0.0.1:8765", "https://events.example.org/"])
  func acceptsOrigins(_ address: String) {
    #expect(ServiceOrigin(address) != nil)
  }

  @Test(arguments: [
    "http://example.org", "https://user:password@example.org", "https://example.org?token=x",
    "https://example.org/path", "http://127.0.0.1.example.org", "file:///tmp/server",
  ])
  func rejectsUnsafeOrAmbiguousOrigins(_ address: String) {
    #expect(ServiceOrigin(address) == nil)
  }
}
