import Foundation
import Photos

enum PhotoService {
    static func save(_ url: URL) async -> LocalizedStringResource {
        guard Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil,
              await PHPhotoLibrary.requestAuthorization(for: .addOnly) == .authorized else {
            return "Дозвольте додавання фото в налаштуваннях."
        }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard response.mimeType?.hasPrefix("image/") == true else { throw URLError(.badServerResponse) }
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
            }
            return "Фото збережено."
        } catch {
            return "Не вдалося зберегти фото."
        }
    }
}
