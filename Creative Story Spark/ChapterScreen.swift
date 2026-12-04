import SwiftUI

struct ChapterScreen<Content: View>: View {
    let chapter: Chapter
    let title: String
    var titleImage: String?
    let buttonTitle: String
    var buttonEnabled: Bool
    let action: () -> Void
    let content: Content

    init(chapter: Chapter, title: String, titleImage: String? = nil, buttonTitle: String, buttonEnabled: Bool = true, action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.chapter = chapter
        self.title = title
        self.titleImage = titleImage
        self.buttonTitle = buttonTitle
        self.buttonEnabled = buttonEnabled
        self.action = action
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    if let titleImage {
                        Image(titleImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 46, height: 46)
                    }
                    Text(title)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ink)
                }
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .safeAreaInset(edge: .bottom) {
            SparkButton(title: buttonTitle, action: action)
                .disabled(!buttonEnabled)
                .opacity(buttonEnabled ? 1 : 0.4)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Color.white)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                StarProgress(current: chapter)
            }
        }
    }
}

struct StarProgress: View {
    let current: Chapter

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Chapter.allCases, id: \.self) { chapter in
                let done = chapter.rawValue < current.rawValue
                let isCurrent = chapter == current
                let size: CGFloat = isCurrent ? 22 : 12
                let color = done || isCurrent ? chapter.color : Color.line
                Circle()
                    .fill(RadialGradient(colors: [color.opacity(0.55), color], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: size * 0.7))
                    .frame(width: size, height: size)
                if chapter != .publish {
                    Capsule()
                        .fill(done ? Color.muted.opacity(0.5) : Color.line)
                        .frame(width: 12, height: 2)
                }
            }
        }
    }
}

struct AssetOrPlaceholder: View {
    let name: String
    let symbol: String
    let colors: [Color]

    var body: some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: symbol)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
    }
}
