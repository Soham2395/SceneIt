//
//  ContentView.swift
//  SceneIt
//
//  Created by Soham Chakraborty on 10/11/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authVM = AuthViewModel()
    @State private var showRegister = false

    var body: some View {
        Group {
            if authVM.isAuthenticated {
                mainTabView
            } else {
                authView
            }
        }
        .tint(Theme.accent)
        .environmentObject(authVM)
    }

    private var authView: some View {
        NavigationStack {
            VStack(spacing: 16) {
                LoginView(viewModel: authVM)
                Button("Don't have an account? Register") { showRegister = true }
                    .buttonStyle(.borderless)
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView(viewModel: authVM)
            }
        }
    }

    private var mainTabView: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }

            NavigationStack { CreateChallengeView() }
                .tabItem { Label("Create", systemImage: "plus.rectangle.on.folder.fill") }

            NavigationStack { LeaderboardView() }
                .tabItem { Label("Leaderboard", systemImage: "trophy.fill") }

            NavigationStack { ProfileView() }
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
    }
}

#Preview {
    ContentView()
}
