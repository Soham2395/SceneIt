import Foundation

final class ProfileViewModel: ObservableObject {
    @Published var user: AppUser? = AppUser(id: "user_123", username: "Soham", profilePicURL: nil, bio: "", totalWins: 5, badges: ["Creator", "Visionary"]) // Placeholder
}
