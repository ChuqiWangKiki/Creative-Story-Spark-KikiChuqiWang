import SwiftUI

struct SampleView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        let sample = SampleStory.story(for: viewModel.story.level)
        ChapterScreen(chapter: .read, title: "Study a sample", buttonTitle: "I finished reading", action: {
            viewModel.go(.setting)
        }) {
            Color.clear
                .frame(height: 210)
                .overlay {
                    AssetOrPlaceholder(name: sample.imageName, symbol: "book.fill", colors: [Color(hex: 0x22305A), Color(hex: 0x2F6B4F)])
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
            Text(sample.title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)
            ForEach(sample.sections, id: \.self) { section in
                Text(section.heading)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.readBlue)
                    .padding(.top, 6)
                ForEach(section.paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.system(size: 19, design: .rounded))
                        .foregroundStyle(Color.ink)
                        .lineSpacing(6)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SampleView()
    }
    .environment(StoryViewModel())
}
