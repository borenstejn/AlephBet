import SwiftUI

// MARK: - View Extensions

extension View {
    /// Applique une direction de layout de droite a gauche pour l'hebreu
    func hebrewLayout() -> some View {
        self.environment(\.layoutDirection, .rightToLeft)
    }

    /// Applique un style de carte avec ombre
    func cardStyle() -> some View {
        self
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    /// Applique un feedback haptique lors d'un tap
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
        self.onTapGesture {
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.impactOccurred()
        }
    }

    /// Conditionnel modifier
    @ViewBuilder
    func `if`<Transform: View>(
        _ condition: Bool,
        transform: (Self) -> Transform
    ) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// Applique un placeholder si la condition est vraie
    @ViewBuilder
    func placeholder<Content: View>(
        when shouldShow: Bool,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: .leading) {
            if shouldShow {
                placeholder()
            }
            self
        }
    }
}

// MARK: - Animation Extensions

extension Animation {
    /// Animation de carte flip
    static var cardFlip: Animation {
        .spring(response: 0.5, dampingFraction: 0.8)
    }

    /// Animation de slide
    static var slide: Animation {
        .easeInOut(duration: 0.3)
    }

    /// Animation de bounce
    static var bounce: Animation {
        .spring(response: 0.4, dampingFraction: 0.6)
    }
}

// MARK: - Transition Extensions

extension AnyTransition {
    /// Transition de carte (slide + opacity)
    static var card: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    /// Transition de scale avec opacity
    static var scaleAndFade: AnyTransition {
        .scale.combined(with: .opacity)
    }
}
