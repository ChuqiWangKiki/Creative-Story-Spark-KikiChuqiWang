import SwiftUI

struct AIImageView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .imagine, title: "AI is generating a story image…", buttonTitle: "Start writing", buttonEnabled: viewModel.storyImage != nil, action: {
            viewModel.go(.beginning)
        }) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let image = viewModel.storyImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Color(hex: 0xF3F1EC)
                            if viewModel.isGenerating {
                                VStack(spacing: 14) {
                                    Image("dino")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 90)
                                    ProgressView()
                                }
                            } else if !viewModel.errorMessage.isEmpty {
                                VStack(spacing: 12) {
                                    Text(viewModel.errorMessage)
                                        .font(.system(.body, design: .rounded, weight: .semibold))
                                        .foregroundStyle(Color.muted)
                                        .multilineTextAlignment(.center)
                                    Button("Try again") {
                                        Task { await viewModel.generateImage() }
                                    }
                                    .font(.system(.headline, design: .rounded, weight: .heavy))
                                    .foregroundStyle(Color.ink)
                                }
                                .padding(24)
                            }
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
        }
        .task {
            await viewModel.generateImage()
        }
    }
}

#Preview {
    NavigationStack {
        AIImageView()
    }
    .environment(StoryViewModel())
}
