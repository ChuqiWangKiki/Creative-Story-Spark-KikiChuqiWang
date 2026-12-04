import SwiftUI

struct NotesView: View {
    @Environment(StoryViewModel.self) private var viewModel

    var body: some View {
        ChapterScreen(chapter: .revise, title: "Dino’s notes", titleImage: "dino_badge", buttonTitle: "Revise my story", buttonEnabled: !viewModel.notes.isEmpty, action: {
            viewModel.go(.revise)
        }) {
            if !viewModel.notes.isEmpty {
                ForEach(viewModel.notes) { note in
                    NoteCard(note: note)
                }
            } else if viewModel.isGenerating {
                HStack(spacing: 12) {
                    Image("dino")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60)
                    ProgressView()
                }
                .frame(maxWidth: .infinity, minHeight: 200)
            } else if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(Color.muted)
                Button("Try again") {
                    Task { await viewModel.generateNotes() }
                }
                .font(.system(.headline, design: .rounded, weight: .heavy))
                .foregroundStyle(Color.ink)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            ChatWithDinoButton(examples: ["Help me revise my story using the content and language usage criteria", "Help me creatively reflect on my story"], onNotesPage: true)
                .padding(.trailing, 16)
                .padding(.bottom, 92)
        }
        .task {
            await viewModel.generateNotes()
        }
    }
}

struct NoteCard: View {
    let note: StoryNote

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(note.isGlow ? "Glow" : "Grow")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundStyle(note.isGlow ? Color.writeGreen : Color.reviseRust)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(RoundedRectangle(cornerRadius: 6).fill((note.isGlow ? Color.writeGreen : Color.reviseRust).opacity(0.12)))
            if let quote = note.quote, !quote.isEmpty {
                Text("“\(quote)”")
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(Color.muted)
            }
            Text(note.text)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color.white))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.line, lineWidth: 1))
    }
}

#Preview {
    NavigationStack {
        NotesView()
    }
    .environment(StoryViewModel())
}
