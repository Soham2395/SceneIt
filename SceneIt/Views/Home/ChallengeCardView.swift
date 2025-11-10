import SwiftUI

struct ChallengeCardView: View {
    let challenge: Challenge

    var body: some View {
        GlassContainer(cornerRadius: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(challenge.title)
                    .font(.system(.headline, design: .rounded))
                Text(challenge.description ?? "")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack {
                    if let name = challenge.creatorName {
                        Label(name, systemImage: "person.circle")
                    }
                    Spacer()
                    Label(timeRemainingString(), systemImage: "hourglass")
                }
                .font(.caption)
            }
        }
        .pressEffect()
        .transition(.opacity.combined(with: .scale))
    }

    private func timeRemainingString() -> String {
        let remaining = max(0, Int(challenge.expiresAt.timeIntervalSinceNow))
        let hours = remaining / 3600
        let minutes = (remaining % 3600) / 60
        return String(format: "%02dh %02dm", hours, minutes)
    }
}

#Preview {
    ChallengeCardView(challenge: Challenge(title: "A Lonely Teacup in the Rain", description: "", creatorId: "user_123", creatorName: "Soham", creatorAvatarURL: nil, expiresAt: Date().addingTimeInterval(4000), referenceImageURL: nil))
}
