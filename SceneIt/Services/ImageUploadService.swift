import Foundation
import UIKit

final class ImageUploadService {
    func upload(imageData: Data, path: String) async throws -> String {
        // TODO: Use Firebase Storage; return URL string
        // Placeholder returns a fake URL
        return "https://example.com/" + path
    }
}
