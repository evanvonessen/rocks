import SwiftUI

/// Two inks for a poster, selected consistently across app launches.
struct PrintColors {
  let paper: Color
  let ink: Color
  let plate: Int

  init(artist: String) {
    let index = artist.utf8.reduce(31) { ($0 &* 33) &+ Int($1) } & Int.max
    plate = (index / 307) % 4
    let inks: [(Color, Color)] = [
      (Palette.lime, Color(red: 0.07, green: 0.21, blue: 0.13)),
      (Color(red: 0.97, green: 0.49, blue: 0.68), Color(red: 0.4, green: 0.05, blue: 0.2)),
      (Color(red: 0.29, green: 0.28, blue: 1), Color(red: 0.83, green: 0.9, blue: 1)),
      (Color(red: 1, green: 0.36, blue: 0.1), Color(red: 0.24, green: 0.06, blue: 0.04)),
      (Color(red: 0.73, green: 0.64, blue: 1), Color(red: 0.16, green: 0.1, blue: 0.5)),
      (Color(red: 1, green: 0.83, blue: 0.28), Color(red: 0.35, green: 0.13, blue: 0.02)),
      (Color(red: 0.28, green: 0.88, blue: 0.93), Color(red: 0.06, green: 0.17, blue: 0.48)),
    ]
    (paper, ink) = inks[(index / 13) % inks.count]
  }
}
