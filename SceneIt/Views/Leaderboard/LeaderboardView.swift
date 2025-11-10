import SwiftUI

struct LeaderboardView: View {
    struct Leader: Identifiable { let id = UUID(); let name: String; let wins: Int }
    let leaders: [Leader] = [
        .init(name: "Soham", wins: 5),
        .init(name: "Alex", wins: 3),
        .init(name: "Priya", wins: 2)
    ]

    var body: some View {
        List(leaders) { leader in
            HStack {
                Image(systemName: "trophy")
                Text(leader.name)
                Spacer()
                Text("\(leader.wins)")
            }
        }
        .navigationTitle("Leaderboard")
    }
}

#Preview { NavigationStack { LeaderboardView() } }
