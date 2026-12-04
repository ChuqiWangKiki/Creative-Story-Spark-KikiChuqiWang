import SwiftUI

struct UniverseView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ZStack {
            SpaceBackground()

            VStack(spacing: 0) {
                Text("Your Creative Story Universe")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 40)

                Spacer()

                StarRouteMap(current: .read) {
                    viewModel.go(.myUniverse)
                }
                .frame(height: 360)

                Spacer()

                SparkButton(title: "Start a new story", onDark: true) {
                    viewModel.startNewStory()
                }
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 22)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct StarRouteMap: View {
    var current: Chapter
    var onTapPublish: () -> Void = {}
    private let points: [CGPoint] = [
        CGPoint(x: 0.13, y: 0.79),
        CGPoint(x: 0.31, y: 0.49),
        CGPoint(x: 0.55, y: 0.66),
        CGPoint(x: 0.75, y: 0.30),
        CGPoint(x: 0.89, y: 0.11)
    ]

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let spots = points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }

            ZStack {
                Path { path in
                    path.move(to: spots[0])
                    for spot in spots.dropFirst() { path.addLine(to: spot) }
                }
                .stroke(.white.opacity(0.45), style: StrokeStyle(lineWidth: 1.8, dash: [3, 6]))

                ForEach(Chapter.allCases, id: \.self) { chapter in
                    let spot = spots[chapter.rawValue]
                    let isCurrent = chapter == current
                    VStack(spacing: 8) {
                        ZStack {
                            if isCurrent {
                                Circle().fill(chapter.color.opacity(0.22)).frame(width: 64, height: 64)
                                Circle().fill(chapter.color.opacity(0.4)).frame(width: 42, height: 42)
                            }
                            Image(systemName: isCurrent ? "star.fill" : "star")
                                .font(.system(size: isCurrent ? 30 : 22, weight: .semibold))
                                .foregroundStyle(isCurrent ? Color(red: 0.55, green: 0.71, blue: 0.90) : .white.opacity(0.7))
                        }
                        .frame(width: 64, height: 64)
                        Text(chapter.title.uppercased())
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(.white.opacity(isCurrent ? 1 : 0.7))
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if chapter == .publish {
                            onTapPublish()
                        }
                    }
                    .position(x: spot.x, y: spot.y + 12)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        UniverseView()
    }
    .environment(StoryViewModel())
}
