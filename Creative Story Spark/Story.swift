import Foundation
import FirebaseFirestore

enum ReadingLevel: String, Codable, CaseIterable {
    case emerging = "Emerging level"
    case intermediate = "Intermediate level"
    case advanced = "Advanced level"

    var bars: Int {
        switch self {
        case .emerging: return 1
        case .intermediate: return 2
        case .advanced: return 3
        }
    }
}

struct StoryPage: Codable, Hashable {
    var text = ""
    var imageURL = ""
}

struct Story: Codable, Identifiable {
    @DocumentID var id: String?
    var level: ReadingLevel = .emerging
    var setting = ""
    var characters: [String] = []
    var title = ""
    var author = ""
    var beginning = ""
    var draft = ""
    var imageURL = ""
    var pages: [StoryPage] = []
    var published = false
    var updatedAt = Date()

    var fullText: String {
        [beginning, draft]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }
}

struct StoryNote: Codable, Identifiable {
    var id = UUID()
    var kind: String
    var quote: String?
    var text: String

    var isGlow: Bool {
        kind.lowercased() == "glow"
    }

    enum CodingKeys: String, CodingKey {
        case kind, quote, text
    }
}

struct StorybookText: Codable {
    var title: String
    var pages: [String]
}
