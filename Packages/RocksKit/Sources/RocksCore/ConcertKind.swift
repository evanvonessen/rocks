/// The format advertised by the promoter, independent of the artist's genre.
public enum ConcertKind: String, Codable, CaseIterable, Sendable {
  case concert
  case festival
  case club
  case lounge
}
