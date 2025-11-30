import SwiftUI

struct FlashcardView: View {
    let frontText: String
    let backText: String
    let isFlipped: Bool
    let isFrontHebrew: Bool
    let onFlip: () -> Void

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Back of card
            cardSide(text: backText, isHebrew: !isFrontHebrew)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(isFlipped ? 1 : 0)

            // Front of card
            cardSide(text: frontText, isHebrew: isFrontHebrew)
                .opacity(isFlipped ? 0 : 1)
        }
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isFlipped)
        .onTapGesture {
            onFlip()
        }
    }

    private func cardSide(text: String, isHebrew: Bool) -> some View {
        VStack(spacing: 16) {
            Spacer()

            Text(text)
                .font(isHebrew ? .system(size: 96) : .system(size: 48, weight: .medium))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 20)
                .environment(\.layoutDirection, isHebrew ? .rightToLeft : .leftToRight)

            Spacer()

            // Hint to flip
            if !isFlipped {
                Text("Appuyer pour retourner")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
}

// MARK: - Flashcard with Info

struct FlashcardWithInfoView: View {
    let item: FlashcardItem
    let isFlipped: Bool
    let isFrontHebrew: Bool
    let onFlip: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            // Main card
            FlashcardView(
                frontText: isFrontHebrew ? item.hebrewText : item.phoneticText,
                backText: isFrontHebrew ? item.phoneticText : item.hebrewText,
                isFlipped: isFlipped,
                isFrontHebrew: isFrontHebrew,
                onFlip: onFlip
            )
            .frame(height: 300)

            // Info section (visible when flipped)
            if isFlipped {
                VStack(spacing: 8) {
                    Text(item.name)
                        .font(.headline)

                    Text(item.details)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.spring(response: 0.4), value: isFlipped)
    }
}

// MARK: - Preview

#Preview {
    VStack {
        FlashcardView(
            frontText: "א",
            backText: "Aleph",
            isFlipped: false,
            isFrontHebrew: true,
            onFlip: {}
        )
        .frame(height: 300)
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
