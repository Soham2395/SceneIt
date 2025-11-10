import Foundation
import Combine

final class SubmissionViewModel: ObservableObject {
    @Published var submissions: [Submission] = []
    @Published var isUploading: Bool = false

    func submitEntry(challengeId: String, imageData: Data, caption: String?) async throws {
    }

    func vote(submissionId: String) async throws {
    }
}
