import SwiftUI

struct VoteView: View {
    let submissions: [Submission] = [] // TODO: Inject from VM

    var body: some View {
        List(submissions) { sub in
            HStack {
                AsyncImage(url: URL(string: sub.imageURL)) { image in
                    image.resizable().scaledToFill()
                } placeholder: { Color.gray.opacity(0.2) }
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading) {
                    Text(sub.caption ?? "")
                    Text("Votes: \(sub.votes)").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Vote") { /* TODO */ }
            }
        }
        .navigationTitle("Vote")
    }
}

#Preview { NavigationStack { VoteView() } }
