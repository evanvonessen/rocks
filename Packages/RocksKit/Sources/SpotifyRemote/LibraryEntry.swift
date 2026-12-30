struct LibraryEntry: Decodable {
  struct Artist: Decodable {
    let name: String
  }

  let id: String?
  let name: String
  let artists: [Artist]?
  let explicit: Bool?
}
