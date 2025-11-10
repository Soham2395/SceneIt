import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var showError: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Image(systemName: "sparkles.rectangle.stack")
                    .font(.system(size: 42, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .modifier(SymbolPulseIfAvailable())
                Text("SceneIt Challenge")
                    .font(.system(.largeTitle, design: .rounded)).bold()
            }
            .padding(.bottom, 8)

            GlassContainer {
                VStack(spacing: 14) {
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

                    Button(action: { Task { await viewModel.signIn() } }) {
                        HStack {
                            if viewModel.isLoading { ProgressView().tint(.white) }
                            Text(viewModel.isLoading ? "Signing In..." : "Sign In")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(viewModel.isLoading || viewModel.email.isEmpty || viewModel.password.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.primary)
                    .pressEffect()
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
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
    LoginView(viewModel: AuthViewModel())
}
