import Foundation

struct AppUser: Identifiable, Codable {
    var id: String
    var username: String
    var profilePicURL: String?
    var bio: String?
    var totalWins: Int
    var badges: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case profilePicURL = "profile_pic"
        case bio
        case totalWins = "total_wins"
        case badges
    }
}
