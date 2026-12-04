import SwiftUI

struct SpaceBackground: View {
    var seed: UInt64 = 7

    var body: some View {
        ZStack {
            Color.space
            RadialGradient(colors: [Color.publishPlum.opacity(0.65), .clear], center: UnitPoint(x: 0.18, y: 0.22), startRadius: 0, endRadius: 260)
            RadialGradient(colors: [Color(red: 0.18, green: 0.44, blue: 0.53).opacity(0.6), .clear], center: UnitPoint(x: 0.9, y: 0.15), startRadius: 0, endRadius: 240)
            RadialGradient(colors: [Color.reviseRust.opacity(0.4), .clear], center: UnitPoint(x: 0.75, y: 0.7), startRadius: 0, endRadius: 260)
            RadialGradient(colors: [Color.imagineAmber.opacity(0.22), .clear], center: UnitPoint(x: 0.25, y: 0.85), startRadius: 0, endRadius: 220)
            StarField(seed: seed)
        }
        .ignoresSafeArea()
    }
}

struct StarField: View {
    var seed: UInt64 = 7
    var count = 160

    var body: some View {
        Canvas { context, size in
            var random = SeededRandom(seed: seed)
            for _ in 0..<count {
                let x = random.next() * size.width
                let y = random.next() * size.height
                let radius = 0.4 + random.next() * 1.2
                let opacity = 0.35 + random.next() * 0.65
                let rect = CGRect(x: x, y: y, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(opacity)))
            }
        }
    }
}

#Preview {
    SpaceBackground()
}
