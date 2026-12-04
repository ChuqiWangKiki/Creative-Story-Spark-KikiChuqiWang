import SwiftUI

struct ReaderView: View {
    @Environment(StoryViewModel.self) private var viewModel
    let firstRead: Bool
    @State private var currentPage = 0

    var book: Story {
        viewModel.readingStory ?? viewModel.story
    }

    var body: some View {
        let pages = book.pages
        ZStack {
            SpaceBackground(seed: 11)
            VStack(spacing: 22) {
                Spacer(minLength: 0)
                if pages.isEmpty {
                    ProgressView()
                        .tint(.white)
                } else {
                    PageCurlView(pages: pages.map { BookPageView(page: $0) }, currentPage: $currentPage)
                        .frame(height: 470)
                        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6, bottomTrailingRadius: 20, topTrailingRadius: 20))
                        .shadow(color: .black.opacity(0.5), radius: 24, y: 14)
                        .id(book.id)

                    HStack {
                        Button {
                            withAnimation { currentPage = max(0, currentPage - 1) }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .heavy))
                                .foregroundStyle(.white)
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(.white.opacity(0.12)))
                                .overlay(Circle().stroke(.white.opacity(0.4), lineWidth: 1.5))
                        }
                        .opacity(currentPage == 0 ? 0 : 1)
                        .disabled(currentPage == 0)

                        Spacer()
                        HStack(spacing: 7) {
                            ForEach(pages.indices, id: \.self) { index in
                                Capsule()
                                    .fill(index == currentPage ? Color.white : Color.white.opacity(0.35))
                                    .frame(width: index == currentPage ? 22 : 8, height: 8)
                            }
                        }
                        .animation(.easeInOut(duration: 0.25), value: currentPage)
                        Spacer()

                        Button {
                            withAnimation { currentPage = min(pages.count - 1, currentPage + 1) }
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .heavy))
                                .foregroundStyle(Color.ink)
                                .frame(width: 56, height: 56)
                                .background(Circle().fill(.white))
                        }
                        .opacity(currentPage == pages.count - 1 ? 0 : 1)
                        .disabled(currentPage == pages.count - 1)
                    }

                    if firstRead {
                        SparkButton(title: "Publish my story", onDark: true, showArrow: false) {
                            viewModel.publish()
                        }
                        .opacity(currentPage == pages.count - 1 ? 1 : 0)
                        .disabled(currentPage != pages.count - 1)
                    } else {
                        SparkButton(title: "Back to my story universe", onDark: true, showArrow: false) {
                            viewModel.backToUniverse()
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct BookPageView: View {
    let page: StoryPage

    var body: some View {
        VStack(spacing: 0) {
            StoryArt(url: page.imageURL)
                .frame(height: 260)
            Text(page.text)
                .font(.system(size: 19, design: .rounded))
                .foregroundStyle(Color.ink)
                .lineSpacing(6)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.horizontal, 22)
                .padding(.vertical, 18)
                .minimumScaleFactor(0.7)
        }
        .background(Color.white)
    }
}
