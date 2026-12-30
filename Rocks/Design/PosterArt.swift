import SwiftUI

struct PosterArt: View {
  let artist: String

  var body: some View {
    let colors = PrintColors(artist: artist)
    Canvas(opaque: true) { context, size in
      let unit = max(size.width, size.height) / 360
      context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(colors.paper))
      context.translateBy(x: size.width / 2, y: size.height / 2)
      context.scaleBy(x: unit, y: unit)
      let ink = GraphicsContext.Shading.color(colors.ink)
      switch colors.plate {
      case 0: orbit(&context, ink)
      case 1: petals(&context, ink)
      case 2: folded(&context, ink)
      default: waves(&context, ink)
      }
    }
    .clipped()
    .accessibilityHidden(true)
  }

  private func orbit(_ context: inout GraphicsContext, _ ink: GraphicsContext.Shading) {
    context.rotate(by: .degrees(-36))
    for index in 0..<38 {
      let shift = CGFloat(index) * 4.8
      let height = 80 + 36 * cos(shift / 36)
      let rect = CGRect(x: -197, y: shift - 94 - height, width: 394, height: height * 2)
      context.stroke(Path(ellipseIn: rect), with: ink, lineWidth: 2.35)
    }
  }

  private func petals(_ context: inout GraphicsContext, _ ink: GraphicsContext.Shading) {
    for _ in 0..<24 {
      context.rotate(by: .degrees(15))
      let leaf = Path(ellipseIn: CGRect(x: 26, y: -10, width: 160, height: 26))
      context.fill(leaf, with: ink)
    }
    for radius in stride(from: 8, through: 220, by: 13) {
      let side = CGFloat(radius * 2)
      let rect = CGRect(x: -side / 2, y: -side / 2, width: side, height: side)
      context.stroke(Path(ellipseIn: rect), with: ink, lineWidth: 1.6)
    }
  }

  private func folded(_ context: inout GraphicsContext, _ ink: GraphicsContext.Shading) {
    for step in 0..<42 {
      context.rotate(by: .degrees(4.2))
      let width = 44 + CGFloat(step) * 8
      let rect = CGRect(x: -width / 2, y: -width / 2, width: width, height: width)
      context.stroke(Path(roundedRect: rect, cornerRadius: width * 0.17), with: ink, lineWidth: 3)
    }
  }

  private func waves(_ context: inout GraphicsContext, _ ink: GraphicsContext.Shading) {
    context.rotate(by: .degrees(-18))
    for line in -32...32 {
      let y = CGFloat(line) * 7
      var path = Path()
      path.move(to: CGPoint(x: -248, y: y))
      for step in -62...62 {
        let x = CGFloat(step) * 4
        let offset = cos(x * 0.035 + y * 0.008) * 85 * exp(-(x * x + y * y) / 16_000)
        path.addLine(to: CGPoint(x: x, y: y + offset))
      }
      context.stroke(path, with: ink, lineWidth: 3.2)
    }
  }
}
