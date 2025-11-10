import SwiftUI

struct CreateChallengeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var challengeVM = ChallengeViewModel()
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var durationSelection: Int = 24
    @State private var isGenerating: Bool = false
    @State private var referenceImageURL: String?
    @State private var isSaving: Bool = false
    @State private var saveMessage: String?

    let durations = [24, 48, 72]

    var body: some View {
        Form {
            Section("Prompt") {
                TextField("Title", text: $title)
                TextField("Description (optional)", text: $description)
                Picker("Duration", selection: $durationSelection) {
                    ForEach(durations, id: \.self) { hours in
                        Text("\(hours) hours").tag(hours)
                    }
                }
            }
            Section("Reference Image") {
                if let ref = referenceImageURL {
                    Text("Generated: \(ref)").font(.footnote)
                }
                Button(isGenerating ? "Generating..." : "Generate via Gemini") {
                    Task { await generateReferenceImage() }
                }.disabled(isGenerating)
            }
            Section {
                Button(isSaving ? "Creating..." : "Create Challenge") {
                    Task { await saveChallenge() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isSaving || title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .navigationTitle("Create Challenge")
        .alert("Challenge", isPresented: .constant(saveMessage != nil)) {
            Button("OK") { saveMessage = nil }
        } message: {
            Text(saveMessage ?? "")
        }
    }

    private func generateReferenceImage() async {
        isGenerating = true
        defer { isGenerating = false }
        // TODO: Call external API; placeholder:
        try? await Task.sleep(nanoseconds: 800_000_000)
        referenceImageURL = "https://example.com/ref.jpg"
    }

    private func saveChallenge() async {
        isSaving = true
        defer { isSaving = false }
        await challengeVM.createChallenge(
            title: title,
            description: description.isEmpty ? nil : description,
            durationHours: durationSelection,
            referenceImageURL: referenceImageURL,
            currentUserId: authVM.currentUserId,
            currentUserName: authVM.currentDisplayName
        )
        saveMessage = challengeVM.errorMessage == nil ? "Challenge created!" : (challengeVM.errorMessage ?? "Failed to create challenge")
        if challengeVM.errorMessage == nil {
            title = ""; description = ""; referenceImageURL = nil
        }
    }
}

#Preview { NavigationStack { CreateChallengeView() } }
