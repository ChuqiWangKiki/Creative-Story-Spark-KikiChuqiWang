import UIKit
import FirebaseAILogic

enum AIError: LocalizedError {
    case emptyAnswer
    case noImage

    var errorDescription: String? {
        switch self {
        case .emptyAnswer:
            return "Dino did not return an answer. Please try again."
        case .noImage:
            return "Dino could not paint the picture. Please try again."
        }
    }
}

struct AIHelper {
    static let textModelName = "gemini-4-hydrogen"
    static let imageModelName = "gemini-nano-banana-2.1"

    static let imageStyle = "3D Disney Pixar animated movie style, soft cinematic lighting, expressive friendly faces, rounded shapes, bright but gentle colors"

    static func ask(_ prompt: String) async throws -> String {
        let ai = FirebaseAI.firebaseAI(backend: .googleAI())
        let model = ai.generativeModel(modelName: textModelName)
        let response = try await model.generateContent(prompt)
        guard let text = response.text, !text.isEmpty else {
            throw AIError.emptyAnswer
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func imageModel() -> GenerativeModel {
        let ai = FirebaseAI.firebaseAI(backend: .googleAI())
        return ai.generativeModel(
            modelName: imageModelName,
            generationConfig: GenerationConfig(responseModalities: [.image])
        )
    }

    static func image(from response: GenerateContentResponse) throws -> UIImage {
        guard let part = response.inlineDataParts.first, let image = UIImage(data: part.data) else {
            throw AIError.noImage
        }
        return image
    }

    static func jsonText(from answer: String, open: Character, close: Character) throws -> Data {
        guard let start = answer.firstIndex(of: open), let end = answer.lastIndex(of: close) else {
            throw AIError.emptyAnswer
        }
        return Data(String(answer[start...end]).utf8)
    }

    nonisolated(unsafe) static var characterImageWorks = true

    static func describe(characters: [String], kidName: String, forImage: Bool = true) -> String {
        characters.map { character in
            if character == Choice.seeYourself {
                let name = kidName.isEmpty ? "the hero" : kidName
                return forImage ? "\(name), the animated cartoon hero shown in the reference picture" : "\(name), a cute smart girl"
            }
            return "a friendly \(character.lowercased())"
        }
        .joined(separator: " and ")
    }

    static func imagePart(_ image: UIImage) -> (any Part)? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        return InlineDataPart(data: data, mimeType: "image/jpeg")
    }

    static func referenceParts(names: [String], characterImage: UIImage?) -> [any Part] {
        names.compactMap { name in
            if name == Choice.seeYourself, let characterImage {
                return imagePart(characterImage)
            }
            guard let choice = Choice.find(name), let image = UIImage(named: choice.imageName) else {
                return nil
            }
            return imagePart(image)
        }
    }

    static func aiCharacter(from photo: UIImage) async throws -> UIImage {
        let prompt = """
        Turn the person in this photo into a friendly 3D animated cartoon character for a storybook.
        Style: \(imageStyle).
        Keep the person's hair, face shape, skin tone, and any glasses or accessories so they are easy to recognize.
        Full body, smiling, waving, standing on a plain soft light background.
        Rules: family-friendly, no words or letters in the image, square image.
        """
        var parts: [any Part] = []
        if let photoPart = imagePart(photo) {
            parts.append(photoPart)
        }
        parts.append(TextPart(prompt))
        let response = try await imageModel().generateContent([ModelContent(role: "user", parts: parts)])
        return try image(from: response)
    }

    static func storyImage(setting: String, characters: [String], kidName: String, characterImage: UIImage?) async throws -> UIImage {
        let prompt = """
        Create one colorful storybook illustration.
        Setting: \(setting).
        Characters: \(describe(characters: characters, kidName: kidName)).
        The reference pictures show the chosen setting and characters. Keep their look and colors.
        Style: \(imageStyle).
        Rules: family-friendly, no scary or violent content, no words or letters in the image, square image.
        """
        let parts = referenceParts(names: [setting] + characters, characterImage: characterImageWorks ? characterImage : nil) + [TextPart(prompt)]
        do {
            let response = try await imageModel().generateContent([ModelContent(role: "user", parts: parts)])
            return try image(from: response)
        } catch {
            guard characterImage != nil, characterImageWorks else { throw error }
            characterImageWorks = false
            print("😡 Story image blocked with AI character, trying without it: \(error)")
            let safeParts = referenceParts(names: [setting] + characters.filter { $0 != Choice.seeYourself }, characterImage: nil) + [TextPart(prompt)]
            let response = try await imageModel().generateContent([ModelContent(role: "user", parts: safeParts)])
            return try image(from: response)
        }
    }

    static func pageImage(text: String, setting: String, characters: [String], kidName: String, references: [UIImage]) async throws -> UIImage {
        let prompt = """
        Illustrate this page of a storybook.
        Page text: \(text)
        Setting: \(setting).
        Characters: \(describe(characters: characters, kidName: kidName)).
        Keep the same characters, colors, and style as the reference pictures.
        Style: \(imageStyle).
        Rules: family-friendly, no scary or violent content, no words or letters in the image, landscape image.
        """
        let parts = references.compactMap { imagePart($0) } + [TextPart(prompt)]
        let response = try await imageModel().generateContent([ModelContent(role: "user", parts: parts)])
        return try image(from: response)
    }

    static func beginning(level: ReadingLevel, setting: String, characters: [String], kidName: String) async throws -> String {
        let levelRule: String
        switch level {
        case .emerging:
            levelRule = "Use short, simple sentences and easy everyday words. Write 3 sentences."
        case .intermediate:
            levelRule = "Use clear sentences with some describing words. Write 3 to 4 sentences."
        case .advanced:
            levelRule = "Use rich vocabulary and varied sentence lengths. Write 4 to 5 sentences."
        }
        let prompt = """
        You are Dino, a friendly dinosaur who helps students in grades 3-5 start their own creative stories.
        Task: Write only the BEGINNING of a story. Introduce the characters and the setting, and end with a small problem or surprise so the student wants to keep writing.
        Setting: \(setting).
        Characters: \(describe(characters: characters, kidName: kidName, forImage: false)).
        Reading level: \(level.rawValue). \(levelRule)
        Rules: Do not write the middle or the end. Keep it kid-friendly. Reply with the story text only, no title.
        """
        return try await ask(prompt)
    }

    static func notes(for story: Story) async throws -> [StoryNote] {
        let prompt = """
        You are Dino, a kind dinosaur writing coach for students in grades 3-5.
        Read the student's story and give feedback using these two frameworks. Use them to decide what to say, but never name the frameworks or show them to the student.

        Framework 1:
        \(Frameworks.contentAndLanguage)

        Framework 2:
        \(Frameworks.digitalStorytelling)

        Student's reading level: \(story.level.rawValue).
        Story:
        \(story.fullText)

        Give exactly 2 notes:
        1. One "Glow": praise one specific thing the student did well.
        2. One "Grow": the single most helpful next step, about the story content or language use.
        For the Grow, quote one short sentence copied exactly from the story, then ask a question or give a hint that helps the student improve it. Never rewrite the story for the student.
        Use simple, warm words a 9-year-old understands. Each note is 1-2 short sentences.
        Reply with JSON only, no other text:
        [{"kind": "Glow", "quote": null, "text": "..."}, {"kind": "Grow", "quote": "...", "text": "..."}]
        """
        let answer = try await ask(prompt)
        let notes = try JSONDecoder().decode([StoryNote].self, from: jsonText(from: answer, open: "[", close: "]"))
        let glow = notes.first { $0.isGlow }
        let grow = notes.first { !$0.isGlow }
        return [glow, grow].compactMap { $0 }
    }

    static func storybook(for story: Story) async throws -> StorybookText {
        let prompt = """
        You are Dino, helping a student in grades 3-5 turn their finished story into a picture book.
        The full story has two parts. Part 1 is the beginning. Part 2 is the middle and the end, written by the student.

        Part 1 (beginning):
        \(story.beginning)

        Part 2 (middle and end):
        \(story.draft)

        Tasks:
        1. Put Part 1 first and Part 2 after it. Every sentence from both parts must appear in the book. Do not skip or shorten anything.
        2. Split the full story into exactly 10 pages in the original order, with a similar amount of text on each page. If the story is short, you may split long sentences at natural pauses so every page has some text.
        3. Keep the original words. You may only fix spelling, capital letters, and punctuation. Do not add new sentences.
        4. Write a short, fun title for the book (at most 7 words).
        Reply with JSON only, no other text:
        {"title": "...", "pages": ["page 1 text", "page 2 text", "... until page 10"]}
        """
        let answer = try await ask(prompt)
        return try JSONDecoder().decode(StorybookText.self, from: jsonText(from: answer, open: "{", close: "}"))
    }

    static func chat(question: String, history: [ChatMessage], story: Story, onNotesPage: Bool) async throws -> String {
        let transcript = history.suffix(10)
            .map { ($0.isDino ? "Dino: " : "Student: ") + $0.text }
            .joined(separator: "\n")
        let frameworks = onNotesPage ? """

        When the student asks to revise using the content and language usage criteria, use Framework 1. When the student asks to creatively reflect, ask 1-2 thoughtful questions using Framework 2. Never name the frameworks.
        Framework 1:
        \(Frameworks.contentAndLanguage)
        Framework 2:
        \(Frameworks.digitalStorytelling)
        """ : ""
        let prompt = """
        You are Dino, a friendly dinosaur writing buddy for a student in grades 3-5.
        The student is writing this story:
        \(story.fullText)
        \(frameworks)

        Rules:
        - Help the student think and write in their own words. Never write the whole middle or end of the story for them.
        - If they ask you to turn their ideas into well-written sentences, use only their ideas, show at most 2 example sentences, and invite them to change the words.
        - If they ask for more details, ask about what characters see, hear, feel, and say, and give 2-3 short ideas.
        - Use simple, warm words a 9-year-old understands. Answer in 2-4 short sentences.
        - Keep everything kid-friendly and safe.

        Conversation so far:
        \(transcript)
        Student: \(question)
        Dino:
        """
        return try await ask(prompt)
    }
}
