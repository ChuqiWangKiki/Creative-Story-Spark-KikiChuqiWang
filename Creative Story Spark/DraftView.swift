import SwiftUI

struct DraftView: View {
    @Environment(StoryViewModel.self) private var viewModel
    let isRevising: Bool
    @State private var speech = SpeechRecognizer()
    @State private var permissionChecked = false
    @State private var dictationBase: String?
    @FocusState private var typing: Bool

    var draftText: Binding<String> {
        Binding(
            get: { viewModel.story.draft },
            set: { viewModel.story.draft = $0 }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("Draft my creative story")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                Spacer()
                if isRevising && viewModel.lastSaved != nil && !viewModel.isSaving {
                    Label("Saved", systemImage: "checkmark")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.writeGreen)
                }
            }

            TextEditor(text: draftText)
                .font(.system(size: 20, design: .rounded))
                .foregroundStyle(Color.ink)
                .lineSpacing(8)
                .scrollContentBackground(.hidden)
                .focused($typing)
                .padding(.horizontal, 15)
                .padding(.top, 12)
                .padding(.bottom, 90)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(hex: 0xFFFEFA))
                        .shadow(color: .black.opacity(0.08), radius: 14, y: 6)
                )
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.line, lineWidth: 1))
            .overlay(alignment: .bottomTrailing) {
                ChatWithDinoButton(examples: ["Turn my ideas into well-written sentences", "Write more details"])
                    .padding(10)
            }

            HStack {
                Spacer()
                MicButton(isRecording: speech.isRecording) {
                    if speech.isRecording {
                        stopTalking()
                    } else {
                        startTalking()
                    }
                }
                Spacer()
            }

            if !speech.errorMessage.isEmpty {
                Text(speech.errorMessage)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.reviseRust)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Color.white)
        .safeAreaInset(edge: .bottom) {
            Group {
                if isRevising {
                    SparkButton(title: "Generate my creative storybook") {
                        Task { await viewModel.saveStory() }
                        viewModel.goToStorybook()
                    }
                } else {
                    SparkButton(title: "Save my writing") {
                        viewModel.saveAndGetNotes()
                    }
                }
            }
            .disabled(viewModel.story.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || speech.isRecording)
            .opacity(viewModel.story.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(Color.white)
        }
        .onChange(of: speech.transcript) {
            showLiveText()
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    typing = false
                }
                .font(.system(.headline, design: .rounded, weight: .heavy))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                StarProgress(current: isRevising ? .revise : .write)
            }
        }
        .task {
            if !permissionChecked {
                permissionChecked = await speech.requestPermissions()
            }
        }
        .task(id: viewModel.story.draft) {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            await viewModel.saveStory()
        }
    }

    func startTalking() {
        guard permissionChecked else {
            Task { permissionChecked = await speech.requestPermissions() }
            return
        }
        typing = false
        dictationBase = viewModel.story.draft.trimmingCharacters(in: .whitespacesAndNewlines)
        speech.start()
        if !speech.isRecording {
            dictationBase = nil
        }
    }

    func showLiveText() {
        guard let base = dictationBase else { return }
        let spoken = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !spoken.isEmpty else { return }
        viewModel.story.draft = base.isEmpty ? spoken : base + " " + spoken
    }

    func stopTalking() {
        guard speech.isRecording else { return }
        speech.stop()
        Task {
            try? await Task.sleep(for: .milliseconds(800))
            showLiveText()
            dictationBase = nil
            speech.finish()
        }
    }
}

struct MicButton: View {
    let isRecording: Bool
    let action: () -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.reviseRust.opacity(isRecording ? 0.18 : 0))
                .frame(width: 104, height: 104)
                .scaleEffect(isRecording ? 1.08 : 0.8)
                .animation(isRecording ? .easeInOut(duration: 0.7).repeatForever(autoreverses: true) : .default, value: isRecording)
            Circle()
                .fill(isRecording ? Color.reviseRust : Color.ink)
                .frame(width: 76, height: 76)
                .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
            Image(systemName: "mic.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: 104, height: 104)
        .contentShape(Circle())
        .onTapGesture {
            action()
        }
        .accessibilityLabel(isRecording ? "Stop talking" : "Start talking")
    }
}

#Preview {
    NavigationStack {
        DraftView(isRevising: false)
    }
    .environment(StoryViewModel())
}
