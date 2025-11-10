import Foundation
import Combine
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var displayName: String = ""
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    var currentUserId: String? {
        #if canImport(FirebaseAuth)
        return Auth.auth().currentUser?.uid
        #else
        return "mock_user"
        #endif
    }

    var currentDisplayName: String? {
        #if canImport(FirebaseAuth)
        return Auth.auth().currentUser?.displayName ?? Auth.auth().currentUser?.email
        #else
        return "Mock User"
        #endif
    }

    init() {
        attachAuthStateListener()
    }

    @MainActor
    private func createUserProfileIfNeeded(uid: String, username: String) async {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)
        do {
            let snapshot = try await userRef.getDocument()
            if !snapshot.exists {
                let data: [String: Any] = [
                    "username": username,
                    "profile_pic": NSNull(),
                    "bio": "",
                    "total_wins": 0,
                    "badges": []
                ]
                try await userRef.setData(data)
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
        #else
        // No-op when Firestore SDK is not present
        #endif
    }

    @MainActor
    private func ensureUserProfileExists(uid: String, username: String) async -> Bool {
        #if canImport(FirebaseFirestore)
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)
        do {
            let snapshot = try await userRef.getDocument()
            if !snapshot.exists {
                await createUserProfileIfNeeded(uid: uid, username: username)
            }
            // Verify
            let verify = try await userRef.getDocument()
            return verify.exists
        } catch {
            self.errorMessage = error.localizedDescription
            return false
        }
        #else
        // Without Firestore, cannot guarantee persistence
        return false
        #endif
    }

    private func attachAuthStateListener() {
        #if canImport(FirebaseAuth)
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            if let user = user {
                Task { @MainActor in
                    let ok = await self.ensureUserProfileExists(uid: user.uid,
                                                                username: user.displayName ?? user.email ?? "")
                    self.isAuthenticated = ok
                }
            } else {
                DispatchQueue.main.async { self.isAuthenticated = false }
            }
        }
        #else
        // Fallback: keep unauthenticated until mock sign-in
        #endif
    }

    @MainActor
    func signIn() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        #if canImport(FirebaseAuth)
        do {
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
            // State listener will ensure profile exists and then flip isAuthenticated
        } catch {
            self.errorMessage = friendlyMessage(for: error)
        }
        #else
        // FirebaseAuth not available: block entry and show message
        self.errorMessage = "FirebaseAuth SDK not available. Add Firebase Auth to proceed."
        #endif
    }

    @MainActor
    func register() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        #if canImport(FirebaseAuth)
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            if !displayName.isEmpty {
                let changeRequest = result.user.createProfileChangeRequest()
                changeRequest.displayName = displayName
                try await changeRequest.commitChanges()
            }
            // Create user profile in Firestore
            await createUserProfileIfNeeded(uid: result.user.uid,
                                            username: displayName.isEmpty ? (result.user.email ?? "") : displayName)
            // State listener will set isAuthenticated after ensuring profile
        } catch {
            self.errorMessage = friendlyMessage(for: error)
        }
        #else
        // FirebaseAuth not available: block entry and show message
        self.errorMessage = "FirebaseAuth SDK not available. Add Firebase Auth to proceed."
        #endif
    }

    func signOut() {
        #if canImport(FirebaseAuth)
        do {
            try Auth.auth().signOut()
            self.isAuthenticated = false
        } catch {
            self.errorMessage = friendlyMessage(for: error)
        }
        #else
        self.isAuthenticated = false
        #endif
    }

    private func friendlyMessage(for error: Error) -> String {
        #if canImport(FirebaseAuth)
        let nsError = error as NSError
        if nsError.domain == AuthErrorDomain {
            let authError = AuthErrorCode(_nsError: nsError)
            switch authError.code {
            case .wrongPassword, .invalidEmail, .userNotFound:
                return "Incorrect credentials. Please try again."
            case .emailAlreadyInUse:
                return "This email is already in use. Try signing in instead."
            case .weakPassword:
                return "Password is too weak. Please use a stronger password."
            case .networkError:
                return "Network error. Check your connection and try again."
            default:
                return nsError.localizedDescription
            }
        }
        return nsError.localizedDescription
        #else
        return (error as NSError).localizedDescription
        #endif
    }
}
