import Foundation
#if canImport(FirebaseCore)
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage
#endif

enum FirebaseService {
    static func configureIfNeeded() {
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("[Firebase] Configured default app: \(String(describing: FirebaseApp.app()))")
        } else {
            print("[Firebase] Default app already configured")
        }
        #endif
    }
}
