import SwiftUI

struct HomeView: View {
    @StateObject var viewModel = ChallengeViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.challenges) { challenge in
                        NavigationLink(value: challenge.id) {
                            ChallengeCardView(challenge: challenge)
                        }
                    }
                }
                .padding()
            }
            .overlay(alignment: .center) {
                if viewModel.isLoading { ProgressView() }
            }
            .navigationTitle("Explore Challenges")
            .onAppear { viewModel.loadChallenges() }
        }
    }
}

#Preview {
    HomeView()
}
