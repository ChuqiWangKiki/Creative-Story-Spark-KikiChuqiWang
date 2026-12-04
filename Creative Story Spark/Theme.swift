import SwiftUI

extension Color {
    static let ink = Color(red: 0.133, green: 0.157, blue: 0.122)
    static let muted = Color(red: 0.420, green: 0.416, blue: 0.369)
    static let line = Color(red: 0.914, green: 0.886, blue: 0.824)
    static let space = Color(red: 0.078, green: 0.102, blue: 0.200)
    static let readBlue = Color(red: 0.231, green: 0.431, blue: 0.647)
    static let imagineAmber = Color(red: 0.890, green: 0.608, blue: 0.176)
    static let writeGreen = Color(red: 0.184, green: 0.478, blue: 0.192)
    static let reviseRust = Color(red: 0.706, green: 0.325, blue: 0.235)
    static let publishPlum = Color(red: 0.416, green: 0.298, blue: 0.576)
}

enum Chapter: Int, CaseIterable {
    case read, imagine, write, revise, publish

    var title: String {
        switch self {
        case .read: return "Read"
        case .imagine: return "Imagine"
        case .write: return "Write"
        case .revise: return "Revise"
        case .publish: return "Publish"
        }
    }

    var color: Color {
        switch self {
        case .read: return .readBlue
        case .imagine: return .imagineAmber
        case .write: return .writeGreen
        case .revise: return .reviseRust
        case .publish: return .publishPlum
        }
    }
}

struct SparkButton: View {
    let title: String
    var onDark = false
    var showArrow = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .heavy))
                if showArrow {
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.system(.headline, design: .rounded, weight: .heavy))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .foregroundStyle(onDark ? Color.ink : Color.white)
            .background(onDark ? Color.white : Color.ink, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct SeededRandom {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double(state >> 11) / Double(1 << 53)
    }
}
