import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false
    @State private var viewModel = StoryViewModel()

    var body: some View {
        Group {
            if !authChecked {
                ZStack {
                    SpaceBackground()
                    ProgressView()
                        .tint(.white)
                }
            } else if signedIn {
                NavigationStack(path: $viewModel.path) {
                    UniverseView()
                        .navigationDestination(for: Route.self) { route in
                            switch route {
                            case .level:
                                LevelView()
                            case .sample:
                                SampleView()
                            case .setting:
                                SettingView()
                            case .characters:
                                CharacterView()
                            case .aiImage:
                                AIImageView()
                            case .beginning:
                                BeginningView()
                            case .draft:
                                DraftView(isRevising: false)
                            case .notes:
                                NotesView()
                            case .revise:
                                DraftView(isRevising: true)
                            case .aiCharacter:
                                AICharacterView()
                            case .storybook:
                                StorybookCoverView()
                            case .reader(let firstRead):
                                ReaderView(firstRead: firstRead)
                            case .myUniverse:
                                MyUniverseView()
                            }
                        }
                }
                .tint(Color.ink)
                .environment(viewModel)
            } else {
                LoginView()
            }
        }
        .task {
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil)
                authChecked = true
            }
        }
    }
}

#Preview {
    ContentView()
}
