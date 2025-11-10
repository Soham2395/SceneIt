import SwiftUI

// Shared visual styles for glassmorphism and subtle animations
struct GlassContainer<Content: View>: View {
    let cornerRadius: CGFloat
    let content: Content
    init(cornerRadius: CGFloat = 20, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }
    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.15), lineWidth: 1)
            )
    }
}

struct PressEffect: ViewModifier {
    @GestureState private var pressed = false
    func body(content: Content) -> some View {
        content
            .scaleEffect(pressed ? 0.98 : 1)
            .opacity(pressed ? 0.95 : 1)
            .animation(.spring(response: 0.35, dampingFraction: 0.75), value: pressed)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($pressed) { _, state, _ in
                        state = true
                    }
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 20) -> some View {
        GlassContainer(cornerRadius: cornerRadius) { self }
    }
    func pressEffect() -> some View { modifier(PressEffect()) }
    func sceneGradientBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [
                    Theme.primary.opacity(0.35),
                    Theme.accent.opacity(0.35),
                    Theme.secondary.opacity(0.35)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()
        )
    }
}

// iOS 16 compatible wrapper for symbolEffect animations
struct SymbolPulseIfAvailable: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.symbolEffect(.pulse.byLayer, options: .repeating)
        } else {
            content
                .scaleEffect(1.0)
        }
    }
}
