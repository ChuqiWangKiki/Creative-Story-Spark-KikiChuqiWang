import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct MyUniverseView: View {
    @Environment(StoryViewModel.self) private var viewModel
    @FirestoreQuery var stories: [Story]

    private let slots: [CGPoint] = [
        CGPoint(x: 0.30, y: 0.22),
        CGPoint(x: 0.70, y: 0.40),
        CGPoint(x: 0.30, y: 0.56),
        CGPoint(x: 0.70, y: 0.74),
        CGPoint(x: 0.32, y: 0.88),
        CGPoint(x: 0.72, y: 0.12)
    ]

    init() {
        let uid = Auth.auth().currentUser?.uid ?? "none"
        _stories = FirestoreQuery(collectionPath: "users/\(uid)/stories", predicates: [.whereField("published", isEqualTo: true)])
    }

    var books: [Story] {
        stories.sorted { $0.updatedAt < $1.updatedAt }
    }

    func bookLayout(count: Int, in size: CGSize) -> (points: [CGPoint], scale: CGFloat) {
        let countScale = min(1, 1.6 / CGFloat(max(count, 1)).squareRoot())
        if count <= slots.count {
            let points = slots.prefix(count).map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            return (Array(points), countScale)
        }
        let rows = (count + 1) / 2
        let rowHeight = size.height / CGFloat(rows)
        let scale = min(countScale, rowHeight / 200)
        let points = (0..<count).map { index in
            let row = CGFloat(index / 2)
            let isLeft = index.isMultiple(of: 2)
            let x = (isLeft ? 0.30 : 0.70) * size.width
            let y = rowHeight * (row + 0.5) + (isLeft ? 0 : rowHeight * 0.25)
            return CGPoint(x: x, y: y)
        }
        return (points, scale)
    }

    var body: some View {
        ZStack {
            DeepSpaceBackground()
            GeometryReader { geo in
                let layout = bookLayout(count: books.count, in: geo.size)
                ZStack {
                    ForEach(Array(books.enumerated()), id: \.offset) { index, book in
                        let spot = layout.points[index]
                        FloatingBook(book: book, tilt: index.isMultiple(of: 2) ? -18 : 18, buttonScale: max(1, 0.7 / layout.scale)) {
                            viewModel.deleteBook(book)
                        }
                            .scaleEffect(layout.scale)
                            .position(x: spot.x, y: spot.y)
                            .onTapGesture {
                                viewModel.openBook(book)
                            }
                    }
                }
            }
            .padding(.vertical, 20)
        }
        .overlay(alignment: .topLeading) {
            Button {
                viewModel.goHome()
            } label: {
                Image(systemName: "house.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(.white.opacity(0.12)))
                    .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 1))
            }
            .padding(.leading, 18)
            .padding(.top, 4)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct FloatingBook: View {
    let book: Story
    let tilt: Double
    var buttonScale: CGFloat = 1
    var onDelete: () -> Void = {}

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(hex: 0x8FD3FF).opacity(0.45), Color(hex: 0x7B6CF0).opacity(0.18), .clear], center: .center, startRadius: 0, endRadius: 110))
                .frame(width: 220, height: 220)
            Ellipse()
                .trim(from: 0.5, to: 1)
                .stroke(Color(hex: 0x9FD8FF).opacity(0.45), lineWidth: 1.4)
                .frame(width: 200, height: 52)
                .rotationEffect(.degrees(-12))
            ZStack(alignment: .bottomLeading) {
                StoryArt(url: book.pages.first?.imageURL ?? book.imageURL)
                LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.title)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(3)
                    Text("by \(book.author)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(.leading, 12)
                .padding(.trailing, 6)
                .padding(.bottom, 9)
            }
            .frame(width: 108, height: 142)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 3, bottomLeadingRadius: 3, bottomTrailingRadius: 9, topTrailingRadius: 9))
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(.black.opacity(0.25))
                    .frame(width: 7)
            }
            .shadow(color: Color(hex: 0x8FD3FF).opacity(0.35), radius: 18)
            .shadow(color: .black.opacity(0.5), radius: 14, y: 12)
            .rotation3DEffect(.degrees(tilt), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            .rotationEffect(.degrees(-4))
            Ellipse()
                .trim(from: 0, to: 0.5)
                .stroke(Color(hex: 0x9FD8FF).opacity(0.75), lineWidth: 1.6)
                .frame(width: 200, height: 52)
                .rotationEffect(.degrees(-12))
            Circle()
                .fill(.white)
                .frame(width: 8, height: 8)
                .shadow(color: Color(hex: 0x9FD8FF), radius: 6)
                .offset(x: -64, y: 26)
            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(.black.opacity(0.55)))
                    .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .scaleEffect(buttonScale)
            .offset(x: 58, y: -74)
            .accessibilityLabel("Delete book")
        }
        .frame(width: 220, height: 200)
        .contentShape(Rectangle())
    }
}

struct DeepSpaceBackground: View {
    var body: some View {
        ZStack {
            Color(hex: 0x060A18)
            RadialGradient(colors: [Color(hex: 0x5B3FA0).opacity(0.55), .clear], center: UnitPoint(x: 0.3, y: 0.35), startRadius: 0, endRadius: 300)
            RadialGradient(colors: [Color(hex: 0x1F7FA8).opacity(0.45), .clear], center: UnitPoint(x: 0.8, y: 0.62), startRadius: 0, endRadius: 280)
            StarField(seed: 42, count: 190)
            GeometryReader { geo in
                ZStack {
                    Planet(colors: [Color(hex: 0xBDE8FF), Color(hex: 0x4A90E2), Color(hex: 0x173A7A), Color(hex: 0x08142E)], size: 92, glow: Color(hex: 0x6FC3FF))
                        .position(x: geo.size.width * 0.84, y: geo.size.height * 0.2)
                    Planet(colors: [Color(hex: 0xE6DAFF), Color(hex: 0x8C74C9), Color(hex: 0x231A45)], size: 30, glow: Color(hex: 0x8C74C9))
                        .position(x: geo.size.width * 0.87, y: geo.size.height * 0.58)
                    Planet(colors: [Color(hex: 0x9FF0E3), Color(hex: 0x5FD4C4), Color(hex: 0x1D5A57)], size: 16, glow: Color(hex: 0x5FD4C4))
                        .position(x: geo.size.width * 0.12, y: geo.size.height * 0.72)
                    RingedPlanet()
                        .position(x: geo.size.width * 0.08, y: geo.size.height * 0.98)
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct Planet: View {
    let colors: [Color]
    let size: CGFloat
    let glow: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(glow.opacity(0.14))
                .frame(width: size * 1.3, height: size * 1.3)
            Circle()
                .fill(RadialGradient(colors: colors, center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.8))
                .frame(width: size, height: size)
        }
    }
}

struct RingedPlanet: View {
    var body: some View {
        ZStack {
            Ellipse()
                .trim(from: 0.5, to: 1)
                .stroke(Color(hex: 0xFFE3C2).opacity(0.7), lineWidth: 10)
                .frame(width: 380, height: 68)
                .rotationEffect(.degrees(-16))
            Circle()
                .fill(RadialGradient(colors: [Color(hex: 0xFFD3A1), Color(hex: 0xE7867A), Color(hex: 0x7A3E7E), Color(hex: 0x1C1236)], center: UnitPoint(x: 0.7, y: 0.28), startRadius: 0, endRadius: 200))
                .frame(width: 236, height: 236)
            Ellipse()
                .trim(from: 0, to: 0.5)
                .stroke(Color(hex: 0xFFE3C2).opacity(0.7), lineWidth: 10)
                .frame(width: 380, height: 68)
                .rotationEffect(.degrees(-16))
        }
    }
}
