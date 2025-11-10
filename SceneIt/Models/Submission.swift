import Foundation

struct Submission: Identifiable, Codable {
    var id: String = UUID().uuidString
    var challengeId: String
    var userId: String
    var imageURL: String
    var caption: String?
    var votes: Int
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id
        case challengeId = "challenge_id"
        case userId = "user_id"
        case imageURL = "image_url"
        case caption
        case votes
        case createdAt = "created_at"
    }
}
