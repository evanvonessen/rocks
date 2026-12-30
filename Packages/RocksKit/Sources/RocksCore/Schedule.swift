import Foundation

/// Decodes a complete catalog before replacing the last usable copy.
public enum Schedule {
  /// Rejects duplicate identifiers and returns future shows in chronological order.
  public static func decode(_ data: Data, after date: Date = .now) throws -> [Concert] {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let concerts = try decoder.decode([Concert].self, from: data)
    guard Set(concerts.map(\.id)).count == concerts.count else {
      throw DecodingError.dataCorrupted(
        .init(codingPath: [], debugDescription: "Duplicate concert ID."))
    }
    return concerts.filter { $0.startsAt > date }.sorted {
      ($0.startsAt, $0.id) < ($1.startsAt, $1.id)
    }
  }
}
