import SwiftUI

struct ProfileView: View {
    @StateObject var viewModel = ProfileViewModel()
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        VStack(spacing: 16) {
            if let user = viewModel.user {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 80, height: 80)
                    .foregroundStyle(.tint)
                Text(user.username).font(.title2).bold()
                Text(user.bio ?? "").foregroundStyle(.secondary)
                HStack(spacing: 24) {
                    VStack { Text("Wins").font(.caption); Text("\(user.totalWins)").bold() }
                    VStack { Text("Badges").font(.caption); Text("\(user.badges.count)").bold() }
                }
                .padding(.top, 8)
                List {
                    Section("Badges") {
                        ForEach(user.badges, id: \.self) { badge in
                            Label(badge, systemImage: "rosette")
                        }
                    }
                }
            }
        }
        .padding()
        .navigationTitle("Profile")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(role: .destructive) {
                    authVM.signOut()
                } label: {
                    Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }
        }
    }
}

#Preview { NavigationStack { ProfileView() } }
