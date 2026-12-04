import SwiftUI

struct StorybookCoverView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ZStack {
            if let first = viewModel.story.pages.first {
                StoryArt(url: first.imageURL, fallback: viewModel.storyImage)
                    .ignoresSafeArea()
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.4), location: 0),
                    .init(color: .clear, location: 0.3),
                    .init(color: .clear, location: 0.55),
                    .init(color: .black.opacity(0.65), location: 1)
                ], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.story.title)
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("by \(viewModel.story.author)")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    SparkButton(title: "Enter my story universe", onDark: true, showArrow: false) {
                        viewModel.enterStoryUniverse()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 40)
                .padding(.bottom, 16)
            } else {
                SpaceBackground()
                VStack(spacing: 16) {
                    Image("dino")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 110)
                    if viewModel.isGenerating {
                        ProgressView(value: Double(viewModel.pagesDone), total: Double(max(viewModel.pagesTotal, 1)))
                            .tint(.white)
                            .frame(width: 180)
                    } else if !viewModel.errorMessage.isEmpty {
                        Text(viewModel.errorMessage)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                        Button("Try again") {
                            Task { await viewModel.generateStorybook() }
                        }
                        .font(.system(.headline, design: .rounded, weight: .heavy))
                        .foregroundStyle(.white)
                    }
                }
                .padding(32)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.generateStorybook()
        }
    }
}

struct StoryArt: View {
    let url: String
    var fallback: UIImage?

    var body: some View {
        Color(hex: 0x1F2A44)
            .overlay {
                if let imageURL = URL(string: url), !url.isEmpty {
                    AsyncImage(url: imageURL) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        if let fallback {
                            Image(uiImage: fallback)
                                .resizable()
                                .scaledToFill()
                        } else {
                            ProgressView()
                                .tint(.white)
                        }
                    }
                } else if let fallback {
                    Image(uiImage: fallback)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
    }
}
