import SwiftUI
import Observation

struct ChatMessage: Identifiable {
    let id = UUID()
    let isDino: Bool
    let text: String
}

@Observable
class ChatViewModel {
    var messages: [ChatMessage] = []
    var input = ""
    var isThinking = false

    func send(_ text: String, story: Story, onNotesPage: Bool) async {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isThinking else { return }
        let history = messages
        messages.append(ChatMessage(isDino: false, text: question))
        input = ""
        isThinking = true
        do {
            let answer = try await AIHelper.chat(question: question, history: history, story: story, onNotesPage: onNotesPage)
            messages.append(ChatMessage(isDino: true, text: answer))
        } catch {
            messages.append(ChatMessage(isDino: true, text: "Oops, I couldn’t think of an answer. Please try again!"))
            print("😡 ERROR chatting: \(error)")
        }
        isThinking = false
    }
}

struct ChatWithDinoButton: View {
    let examples: [String]
    var onNotesPage = false
    @Environment(StoryViewModel.self) private var viewModel
    @State private var showingChat = false

    var body: some View {
        Button {
            showingChat = true
        } label: {
            VStack(spacing: 2) {
                Image("dino")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 66, height: 74)
                    .shadow(color: .black.opacity(0.2), radius: 6, y: 4)
                Text("Chat with Dino")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.white).shadow(color: .black.opacity(0.15), radius: 4, y: 2))
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingChat) {
            ChatSheet(examples: examples, onNotesPage: onNotesPage)
                .environment(viewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

struct ChatSheet: View {
    let examples: [String]
    let onNotesPage: Bool
    @Environment(StoryViewModel.self) private var storyViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var chat = ChatViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image("dino")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 31)
                Text("Dino")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.ink)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(Color.ink)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color(hex: 0xF3F1EC)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        DinoBubble(text: "Hi, I’m Dino. What would you like to ask about your story?")
                        if chat.messages.isEmpty {
                            Text("For example:")
                                .font(.system(size: 12, weight: .heavy, design: .rounded))
                                .foregroundStyle(Color.muted)
                            ForEach(examples, id: \.self) { example in
                                Button {
                                    Task { await chat.send(example, story: storyViewModel.story, onNotesPage: onNotesPage) }
                                } label: {
                                    Text(example)
                                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                                        .foregroundStyle(Color.ink)
                                        .multilineTextAlignment(.leading)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(RoundedRectangle(cornerRadius: 14).stroke(Color.line, lineWidth: 1.5))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        ForEach(chat.messages) { message in
                            if message.isDino {
                                DinoBubble(text: message.text)
                                    .id(message.id)
                            } else {
                                HStack {
                                    Spacer(minLength: 50)
                                    Text(message.text)
                                        .font(.system(size: 15, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 9)
                                        .background(UnevenRoundedRectangle(topLeadingRadius: 16, bottomLeadingRadius: 16, bottomTrailingRadius: 16, topTrailingRadius: 4).fill(Color.ink))
                                }
                                .id(message.id)
                            }
                        }
                        if chat.isThinking {
                            ProgressView()
                                .padding(.leading, 8)
                                .id("thinking")
                        }
                    }
                    .padding(16)
                }
                .onChange(of: chat.messages.count) {
                    if let id = chat.messages.last?.id {
                        withAnimation {
                            proxy.scrollTo(id, anchor: .bottom)
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Ask Dino…", text: $chat.input, axis: .vertical)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .lineLimit(1...4)
                    .submitLabel(.send)
                    .onSubmit {
                        Task { await chat.send(chat.input, story: storyViewModel.story, onNotesPage: onNotesPage) }
                    }
                Button {
                    Task { await chat.send(chat.input, story: storyViewModel.story, onNotesPage: onNotesPage) }
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 15, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.ink))
                }
                .disabled(chat.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || chat.isThinking)
            }
            .padding(.leading, 16)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color(hex: 0xF3F1EC)))
            .padding(12)
        }
        .background(Color.white)
    }
}

struct DinoBubble: View {
    let text: String

    var body: some View {
        HStack {
            Text(text)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 14, bottomTrailingRadius: 14, topTrailingRadius: 14).fill(Color(hex: 0xF3F1EC)))
            Spacer(minLength: 40)
        }
    }
}
