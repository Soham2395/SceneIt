# SceneIt Challenge (SwiftUI + Firebase)

A social, gamified creativity app where users create scene prompts and others respond with photos/drawings/AI images. Users vote, earn badges, and climb a leaderboard.

## Tech Stack
- Swift 5, SwiftUI (iOS 16+)
- MVVM architecture
- Firebase (Auth, Firestore, Storage)
- Optional: Google Sign-In, FCM, Gemini/DALL·E, CoreML/Vision

## Current Status
This repo contains a compiling SwiftUI scaffold with MVVM folders, placeholder services, and screens:
- App shell with TabView: `HomeView`, `CreateChallengeView`, `LeaderboardView`, `ProfileView`
- Auth gating with `LoginView`/`RegisterView` (placeholder auth logic)
- Firebase bootstrap via `FirebaseService.configureIfNeeded()` guarded by `canImport(FirebaseCore)`
- Models and ViewModels stubbed for Firestore integration

## Project Structure
```
SceneIt/
└── SceneIt/
    ├── Models/
    ├── ViewModels/
    ├── Views/
    │   ├── Auth/
    │   ├── Home/
    │   ├── Submissions/
    │   ├── Profile/
    │   └── Leaderboard/
    ├── Services/
    ├── Utilities/
    ├── Assets.xcassets/
    ├── SceneItApp.swift
    └── ContentView.swift
```

## Getting Started
1. Open `SceneIt.xcodeproj` in Xcode 15+.
2. Set deployment target to iOS 16 or later.
3. Add the following Swift Packages (File > Add Packages):
   - `https://github.com/firebase/firebase-ios-sdk` (select FirebaseAuth, FirebaseFirestore, FirebaseStorage, FirebaseCore)
   - `https://github.com/SDWebImage/SDWebImageSwiftUI`
   - `https://github.com/airbnb/lottie-ios` (optional)
   - `https://github.com/google/GoogleSignIn-iOS` (optional)
4. Create a Firebase iOS app and download `GoogleService-Info.plist`.
   - Add it to the Xcode project target (ensure it’s in the app bundle).
   - `SceneItApp` automatically calls `FirebaseApp.configure()` via `FirebaseService` if Firebase is added.

## Firebase Configuration
- In the Firebase console, enable:
  - Authentication: Email/Password (and Google if desired)
  - Firestore Database
  - Storage
- Recommended Firestore data model (example):
```
/challenges/{challenge_id}
  title: string
  description: string
  creator_id: string
  creator_name: string
  creator_avatar_url: string
  expires_at: timestamp
  reference_image_url: string

/challenges/{challenge_id}/submissions/{submission_id}
  user_id: string
  image_url: string
  caption: string
  votes: number
  created_at: timestamp

/users/{user_id}
  username: string
  profile_pic: string
  bio: string
  total_wins: number
  badges: string[]
```

## URL Schemes (Google Sign-In)
If using Google Sign-In:
- Add `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` to your target’s URL Types.
- Add custom URL scheme handling if necessary.

## Privacy Usage Descriptions
Add these keys to `Info.plist`:
- `NSPhotoLibraryUsageDescription`
- `NSCameraUsageDescription`
- `NSPhotoLibraryAddUsageDescription`

## Where to Implement Firebase Logic
- `Services/FirebaseService.swift`: central Firebase bootstrap.
- `ViewModels/AuthViewModel.swift`: replace placeholders with FirebaseAuth sign-in/register/sign-out.
- `ViewModels/ChallengeViewModel.swift`: listen to Firestore challenges collection, create new challenges.
- `ViewModels/SubmissionViewModel.swift`: upload to Storage and create submission docs; implement voting.
- `Services/ImageUploadService.swift`: switch to Firebase Storage and return a download URL.

## Optional AI Integration (Gemini/DALL·E)
- Add your API client and key management. Example endpoint placeholder used in UI.
- Call from `CreateChallengeView.generateReferenceImage()` and `SubmitEntryView` for AI image generation.

## Theming
- Colors in `Utilities/Theme.swift` follow the spec:
  - Primary: #4A90E2
  - Secondary: #FFB300
  - Accent: #7B61FF

## Next Steps
- Replace VM placeholders with real Firebase calls and listeners.
- Add navigation to challenge details, submissions list, and vote screen.
- Add Lottie for confetti on wins and matched geometry transitions.
- Implement push notifications (FCM).
- Harden error handling and loading states.

## Troubleshooting
- If the app crashes at launch: ensure `GoogleService-Info.plist` is in the main target.
- If Firebase symbols are missing: confirm SPM packages are added to the app target.
- If PhotosPicker fails: run on iOS 16+ simulator or device and ensure usage descriptions in `Info.plist`.
