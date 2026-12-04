import SwiftUI

struct BeginningView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .imagine, title: "AI is generating the beginning of the story…", buttonTitle: "Draft my creative story", buttonEnabled: !viewModel.story.beginning.isEmpty, action: {
            viewModel.startDrafting()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                if !viewModel.story.beginning.isEmpty {
                    Text(viewModel.story.beginning)
                        .font(.system(size: 21, design: .rounded))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(8)
                } else if viewModel.isGenerating {
                    HStack(spacing: 12) {
                        Image("dino")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60)
                        ProgressView()
                    }
                    .frame(maxWidth: .infinity, minHeight: 160)
                } else if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(Color.muted)
                    Button("Try again") {
                        Task { await viewModel.generateBeginning() }
                    }
                    .font(.system(.headline, design: .rounded, weight: .heavy))
                    .foregroundStyle(Color.ink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 24)
            .padding(.leading, 30)
            .padding(.trailing, 22)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 8)
            )
            .overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(hex: 0xEFE7D6))
                    .frame(width: 10)
                    .padding(.vertical, 1)
            }
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.line, lineWidth: 1))
        }
        .task {
            await viewModel.generateBeginning()
        }
    }
}

#Preview {
    NavigationStack {
        BeginningView()
    }
    .environment(StoryViewModel())
}
