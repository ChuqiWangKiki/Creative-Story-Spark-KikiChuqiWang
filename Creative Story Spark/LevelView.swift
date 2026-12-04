import SwiftUI

struct LevelView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .read, title: "Choose your level", buttonTitle: "Study a sample", action: {
            viewModel.go(.sample)
        }) {
            VStack(spacing: 12) {
                ForEach(ReadingLevel.allCases, id: \.self) { level in
                    LevelRow(level: level, selected: viewModel.story.level == level) {
                        viewModel.story.level = level
                    }
                }
            }
        }
    }
}

struct LevelRow: View {
    let level: ReadingLevel
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(1...3, id: \.self) { bar in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(bar <= level.bars ? Color.readBlue : Color.line)
                            .frame(width: 5, height: CGFloat(3 + bar * 5))
                    }
                }
                Text(level.rawValue)
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                Spacer()
                Circle()
                    .strokeBorder(selected ? Color.ink : Color.line, lineWidth: selected ? 7 : 2)
                    .frame(width: 22, height: 22)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 84)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(selected ? Color.ink : Color.line, lineWidth: 2.5))
            .shadow(color: .black.opacity(selected ? 0.08 : 0), radius: 10, y: 6)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        LevelView()
    }
    .environment(StoryViewModel())
}
