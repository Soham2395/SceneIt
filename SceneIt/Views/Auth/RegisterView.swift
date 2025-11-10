import SwiftUI

struct RegisterView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var showError: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Create Account")
                .font(.system(.title, design: .rounded)).bold()
                .transition(.opacity)
            GlassContainer {
                VStack(spacing: 14) {
                    TextField("Display Name", text: $viewModel.displayName)
                        .textFieldStyle(.roundedBorder)
                    TextField("Email", text: $viewModel.email)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textFieldStyle(.roundedBorder)
                    SecureField("Password", text: $viewModel.password)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                    // Error is shown via alert; keep UI clean here
                    Button(action: { Task { await viewModel.register() } }) {
                        HStack {
                            if viewModel.isLoading { ProgressView().tint(.white) }
                            Text(viewModel.isLoading ? "Registering..." : "Register")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(viewModel.isLoading || viewModel.email.isEmpty || viewModel.password.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .pressEffect()
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .animation(.easeInOut(duration: 0.25), value: viewModel.isLoading)
        .onChange(of: viewModel.errorMessage) { _, newValue in
            showError = newValue != nil
        }
        .alert("Error", isPresented: $showError, actions: {
            Button("OK") { viewModel.errorMessage = nil }
        }, message: {
            Text(viewModel.errorMessage ?? "Unknown error")
        })
    }
}

#Preview {
    RegisterView(viewModel: AuthViewModel())
}
