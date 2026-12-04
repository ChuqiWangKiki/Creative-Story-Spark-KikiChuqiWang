import UIKit
import FirebaseStorage

enum ImageStoreError: LocalizedError {
    case noData

    var errorDescription: String? {
        "The picture could not be saved. Please try again."
    }
}

enum ImageStore {
    static func upload(_ image: UIImage, path: String) async throws -> String {
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            throw ImageStoreError.noData
        }
        let reference = Storage.storage().reference().child(path)
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        _ = try await reference.putDataAsync(data, metadata: metadata)
        let url = try await reference.downloadURL()
        return url.absoluteString
    }

    static func deleteFolder(_ path: String) async {
        let folder = Storage.storage().reference().child(path)
        guard let list = try? await folder.listAll() else { return }
        for item in list.items {
            try? await item.delete()
        }
    }
}
