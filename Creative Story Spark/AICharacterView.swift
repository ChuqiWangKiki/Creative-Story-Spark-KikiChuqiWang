import SwiftUI

struct AICharacterView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .imagine, title: "Generating your AI character based on your photo…", buttonTitle: "Use my AI character", buttonEnabled: viewModel.aiCharacterImage != nil, action: {
            viewModel.useAICharacter()
        }) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let image = viewModel.aiCharacterImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        ZStack {
                            Image("Kiki")
                                .resizable()
                                .scaledToFill()
                                .blur(radius: viewModel.isGenerating ? 6 : 0)
                                .opacity(0.55)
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
                                        .foregroundStyle(Color.ink)
                                        .multilineTextAlignment(.center)
                                    Button("Try again") {
                                        Task { await viewModel.generateAICharacter() }
                                    }
                                    .font(.system(.headline, design: .rounded, weight: .heavy))
                                    .foregroundStyle(Color.ink)
                                }
                                .padding(20)
                                .background(RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.9)))
                                .padding(24)
                            }
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .shadow(color: .black.opacity(0.12), radius: 14, y: 8)
        }
        .task {
            await viewModel.generateAICharacter()
        }
    }
}

#Preview {
    NavigationStack {
        AICharacterView()
    }
    .environment(StoryViewModel())
}
