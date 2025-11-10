import Foundation

struct Challenge: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var description: String?
    var creatorId: String
    var creatorName: String?
    var creatorAvatarURL: String?
    var expiresAt: Date
    var referenceImageURL: String?
    var isClosed: Bool {
        Date() >= expiresAt
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case creatorId = "creator_id"
        case creatorName = "creator_name"
        case creatorAvatarURL = "creator_avatar_url"
        case expiresAt = "expires_at"
        case referenceImageURL = "reference_image_url"
    }
}
