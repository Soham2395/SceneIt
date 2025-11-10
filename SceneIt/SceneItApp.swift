//
//  SceneItApp.swift
//  SceneIt
//
//  Created by Soham Chakraborty on 10/11/25.
//

import SwiftUI
 
// App entry for SceneIt Challenge. Configures Firebase if available.

@main
struct SceneItApp: App {
    init() {
        // Configure Firebase if the SDK is available in the project.
        FirebaseService.configureIfNeeded()
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .sceneGradientBackground()
        }
    }
}
