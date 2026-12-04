import SwiftUI
import Observation
import FirebaseAuth
import FirebaseFirestore

enum Route: Hashable {
    case level
    case sample
    case setting
    case characters
    case aiImage
    case beginning
    case draft
    case notes
    case revise
    case aiCharacter
    case storybook
    case reader(firstRead: Bool)
    case myUniverse
}

@Observable
class StoryViewModel {
    var path: [Route] = []
    var story = Story()
    var storyImage: UIImage?
    var aiCharacterImage: UIImage?
    var notes: [StoryNote] = []
    var readingStory: Story?
    var isGenerating = false
    var isSaving = false
    var lastSaved: Date?
    var errorMessage = ""
    var pagesDone = 0
    var pagesTotal = 0

    var kidName: String {
        UserDefaults.standard.string(forKey: "kidName") ?? ""
    }

    func startNewStory() {
        story = Story()
        story.author = kidName
        storyImage = nil
        notes = []
        readingStory = nil
        lastSaved = nil
        errorMessage = ""
        path = [.level]
    }

    func go(_ route: Route) {
        path.append(route)
    }

    func goHome() {
        path = []
    }

    func toggleCharacter(_ name: String) {
        if let index = story.characters.firstIndex(of: name) {
            story.characters.remove(at: index)
        } else {
            story.characters.append(name)
            if story.characters.count > 2 {
                story.characters.removeFirst()
            }
        }
    }

    func tapSeeYourself() {
        if story.characters.contains(Choice.seeYourself) {
            toggleCharacter(Choice.seeYourself)
        } else {
            errorMessage = ""
            go(.aiCharacter)
        }
    }

    func useAICharacter() {
        if !story.characters.contains(Choice.seeYourself) {
            toggleCharacter(Choice.seeYourself)
        }
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func appendToDraft(_ text: String) {
        let spoken = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !spoken.isEmpty else { return }
        let current = story.draft.trimmingCharacters(in: .whitespacesAndNewlines)
        story.draft = current.isEmpty ? spoken : current + " " + spoken
    }

    func generateAICharacter() async {
        guard aiCharacterImage == nil, !isGenerating else { return }
        guard let photo = UIImage(named: "Kiki") else {
            errorMessage = "Please add the photo named Kiki to Assets."
            return
        }
        isGenerating = true
        errorMessage = ""
        do {
            aiCharacterImage = try await AIHelper.aiCharacter(from: photo)
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR generating AI character: \(error)")
        }
        isGenerating = false
    }

    func goToStoryImage() {
        storyImage = nil
        story.beginning = ""
        errorMessage = ""
        go(.aiImage)
    }

    func startDrafting() {
        go(.draft)
        Task { await saveStory() }
    }

    func saveAndGetNotes() {
        notes = []
        errorMessage = ""
        go(.notes)
        Task { await saveStory() }
    }

    func goToStorybook() {
        story.pages = []
        story.title = ""
        errorMessage = ""
        go(.storybook)
    }

    func enterStoryUniverse() {
        readingStory = story
        go(.reader(firstRead: true))
    }

    func openBook(_ book: Story) {
        readingStory = book
        go(.reader(firstRead: false))
    }

    func publish() {
        story.published = true
        Task { await saveStory() }
        path = [.myUniverse]
    }

    func deleteBook(_ book: Story) {
        guard let uid = Auth.auth().currentUser?.uid, let id = book.id else { return }
        if story.id == id {
            story = Story()
            story.author = kidName
        }
        Task {
            do {
                try await Firestore.firestore().collection("users").document(uid).collection("stories").document(id).delete()
            } catch {
                print("😡 ERROR deleting story: \(error)")
            }
            await ImageStore.deleteFolder("users/\(uid)/stories/\(id)")
        }
    }

    func backToUniverse() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func generateImage() async {
        guard storyImage == nil, !isGenerating else { return }
        isGenerating = true
        errorMessage = ""
        do {
            storyImage = try await AIHelper.storyImage(setting: story.setting, characters: story.characters, kidName: kidName, characterImage: aiCharacterImage)
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR generating image: \(error)")
        }
        isGenerating = false
    }

    func generateBeginning() async {
        guard story.beginning.isEmpty, !isGenerating else { return }
        isGenerating = true
        errorMessage = ""
        do {
            story.beginning = try await AIHelper.beginning(level: story.level, setting: story.setting, characters: story.characters, kidName: kidName)
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR generating beginning: \(error)")
        }
        isGenerating = false
    }

    func generateNotes() async {
        guard notes.isEmpty, !isGenerating else { return }
        isGenerating = true
        errorMessage = ""
        do {
            notes = try await AIHelper.notes(for: story)
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR generating notes: \(error)")
        }
        isGenerating = false
    }

    func generateStorybook() async {
        guard story.pages.isEmpty, !isGenerating else { return }
        guard let uid = Auth.auth().currentUser?.uid else { return }
        isGenerating = true
        errorMessage = ""
        pagesDone = 0
        pagesTotal = 0
        do {
            let book = try await AIHelper.storybook(for: story)
            pagesTotal = book.pages.count
            await saveStory()
            let storyID = story.id ?? UUID().uuidString
            let folder = "users/\(uid)/stories/\(storyID)"

            if let storyImage {
                story.imageURL = try await ImageStore.upload(storyImage, path: "\(folder)/cover.jpg")
            }

            var references: [UIImage] = []
            if let storyImage {
                references.append(storyImage)
            }
            if story.characters.contains(Choice.seeYourself), AIHelper.characterImageWorks, let aiCharacterImage {
                references.append(aiCharacterImage)
            }

            var pages: [StoryPage] = []
            for (index, text) in book.pages.enumerated() {
                var url = story.imageURL
                if let image = try? await AIHelper.pageImage(text: text, setting: story.setting, characters: story.characters, kidName: kidName, references: references) {
                    url = (try? await ImageStore.upload(image, path: "\(folder)/page\(index + 1).jpg")) ?? story.imageURL
                }
                pages.append(StoryPage(text: text, imageURL: url))
                pagesDone = index + 1
                pagesTotal = book.pages.count
            }

            story.title = book.title
            story.author = kidName
            story.pages = pages
            await saveStory()
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR generating storybook: \(error)")
        }
        isGenerating = false
    }

    func saveStory() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        isSaving = true
        let stories = Firestore.firestore().collection("users").document(uid).collection("stories")
        let document: DocumentReference
        if let id = story.id {
            document = stories.document(id)
        } else {
            document = stories.document()
        }
        story.id = document.documentID
        story.updatedAt = Date()
        do {
            let data = try Firestore.Encoder().encode(story)
            try await document.setData(data)
            lastSaved = Date()
        } catch {
            print("😡 ERROR saving story: \(error)")
        }
        isSaving = false
    }
}
