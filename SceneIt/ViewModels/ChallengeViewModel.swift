import Foundation
import Combine
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

final class ChallengeViewModel: ObservableObject {
    @Published var challenges: [Challenge] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    private var listener: Any?

    func loadChallenges() {
        isLoading = true
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        // Detach previous listener if any
        if let handle = listener as? ListenerRegistration { handle.remove() }
        listener = db.collection("challenges")
            .order(by: "expires_at", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    DispatchQueue.main.async { self.errorMessage = error.localizedDescription; self.isLoading = false }
                    return
                }
                let docs = snapshot?.documents ?? []
                let items: [Challenge] = docs.compactMap { doc in
                    let data = doc.data()
                    let title = data["title"] as? String ?? ""
                    let description = data["description"] as? String
                    let creatorId = data["creator_id"] as? String ?? ""
                    let creatorName = data["creator_name"] as? String
                    let creatorAvatarURL = data["creator_avatar_url"] as? String
                    let ref = data["reference_image_url"] as? String
                    var expiresAt = Date()
                    if let ts = data["expires_at"] as? Timestamp { expiresAt = ts.dateValue() }
                    return Challenge(id: doc.documentID,
                                     title: title,
                                     description: description,
                                     creatorId: creatorId,
                                     creatorName: creatorName,
                                     creatorAvatarURL: creatorAvatarURL,
                                     expiresAt: expiresAt,
                                     referenceImageURL: ref)
                }
                DispatchQueue.main.async {
                    self.challenges = items
                    self.isLoading = false
                }
            }
        #else
        // Fallback sample
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.challenges = [
                Challenge(title: "A Lonely Teacup in the Rain", description: "", creatorId: "user_123", creatorName: "Soham", creatorAvatarURL: nil, expiresAt: Date().addingTimeInterval(60*60*24), referenceImageURL: nil)
            ]
            self.isLoading = false
        }
        #endif
    }

    func createChallenge(title: String, description: String?, durationHours: Int, referenceImageURL: String?, currentUserId: String? = nil, currentUserName: String? = nil) async {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        let expires = Date().addingTimeInterval(TimeInterval(durationHours * 3600))
        var payload: [String: Any] = [
            "title": title,
            "description": description ?? "",
            "creator_id": currentUserId ?? "",
            "creator_name": currentUserName ?? "",
            "creator_avatar_url": "",
            "expires_at": Timestamp(date: expires),
            "reference_image_url": referenceImageURL ?? ""
        ]
        do {
            _ = try await db.collection("challenges").addDocument(data: payload)
        } catch {
            DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
        }
        #else
        DispatchQueue.main.async { self.errorMessage = "FirebaseFirestore SDK not available. Add Firebase Firestore package to enable writes." }
        #endif
    }
}
