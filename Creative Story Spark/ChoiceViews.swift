import SwiftUI

struct ChoiceCard: View {
    let choice: Choice
    let isOn: Bool
    var height: CGFloat = 160
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Color.clear
                .frame(height: height)
                .overlay {
                    AssetOrPlaceholder(name: choice.imageName, symbol: choice.symbol, colors: choice.colors)
                }
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
                }
                .overlay(alignment: .bottomLeading) {
                    Text(choice.name)
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .padding(12)
                }
                .overlay(alignment: .topTrailing) {
                    if isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .black))
                            .foregroundStyle(Color.ink)
                            .frame(width: 28, height: 28)
                            .background(Circle().fill(.white))
                            .padding(10)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(isOn ? Color.ink : .clear, lineWidth: 3))
        }
        .buttonStyle(.plain)
    }
}

struct ChoiceGrid: View {
    let choices: [Choice]
    let selected: [String]
    let onTap: (Choice) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            ForEach(choices) { choice in
                ChoiceCard(choice: choice, isOn: selected.contains(choice.name)) {
                    onTap(choice)
                }
            }
        }
    }
}

struct SettingView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .imagine, title: "Choose a setting", buttonTitle: "Choose characters", buttonEnabled: !viewModel.story.setting.isEmpty, action: {
            viewModel.go(.characters)
        }) {
            ChoiceGrid(choices: Choice.settings, selected: [viewModel.story.setting]) { choice in
                viewModel.story.setting = choice.name
            }
        }
    }
}

struct CharacterView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .imagine, title: "Choose characters", buttonTitle: "Generate AI image", buttonEnabled: !viewModel.story.characters.isEmpty, action: {
            viewModel.goToStoryImage()
        }) {
            ChoiceCard(choice: Choice.featuredCharacter, isOn: viewModel.story.characters.contains(Choice.seeYourself), height: 172) {
                viewModel.tapSeeYourself()
            }
            ChoiceGrid(choices: Choice.characters, selected: viewModel.story.characters) { choice in
                viewModel.toggleCharacter(choice.name)
            }
        }
    }
}

#Preview {
    NavigationStack {
        CharacterView()
    }
    .environment(StoryViewModel())
}
