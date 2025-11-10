import SwiftUI
import PhotosUI

struct SubmitEntryView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var caption: String = ""

    var body: some View {
        Form {
            Section("Image") {
                if let data = selectedImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                PhotosPicker("Choose Photo", selection: $selectedItem, matching: .images)
                    .onChange(of: selectedItem) { _, newValue in
                        Task {
                            if let data = try? await newValue?.loadTransferable(type: Data.self) {
                                selectedImageData = data
                            }
                        }
                    }
                Button("Generate AI Image (optional)") {
                    // TODO: Hook to Gemini/DALL·E
                }
            }
            Section("Caption") {
                TextField("Say something about your entry", text: $caption)
            }
            Section {
                Button("Submit Entry") {
                    // TODO: Upload
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedImageData == nil)
            }
        }
        .navigationTitle("Submit Entry")
    }
}

#Preview { NavigationStack { SubmitEntryView() } }
