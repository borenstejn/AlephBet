import SwiftUI

struct ModuleSelectionView: View {
    let module: AppState.ModuleType

    @State private var selectedMode: ExerciseMode = .flashcards
    @State private var selectedDirection: FlashcardDirection = .hebrewToPhonetic
    @State private var cardsPerSession: Int = 20

    enum ExerciseMode: String, CaseIterable {
        case flashcards = "Flashcards"
        case quiz = "Quiz"

        var icon: String {
            switch self {
            case .flashcards: return "rectangle.on.rectangle"
            case .quiz: return "questionmark.circle"
            }
        }

        var description: String {
            switch self {
            case .flashcards: return "Reviser avec des cartes"
            case .quiz: return "Tester vos connaissances"
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Module header
                moduleHeader

                // Mode selection
                modeSelection

                // Direction selection (for flashcards)
                if selectedMode == .flashcards {
                    directionSelection
                }

                // Start button
                startButton
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(module.rawValue)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Module Header

    private var moduleHeader: some View {
        VStack(spacing: 12) {
            Text(module.hebrewName)
                .font(.system(size: 48))

            Text(module.description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 16) {
                Label("\(itemCount) elements", systemImage: "character.textbox")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }

    private var itemCount: Int {
        switch module {
        case .letters: return DataService.shared.getLetters().count
        case .vowels: return DataService.shared.getVowels().count
        case .syllables: return DataService.shared.getSyllables().count
        case .words: return DataService.shared.getWords().count
        }
    }

    // MARK: - Mode Selection

    private var modeSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mode d'exercice")
                .font(.headline)

            HStack(spacing: 12) {
                ForEach(ExerciseMode.allCases, id: \.self) { mode in
                    ModeButton(
                        mode: mode,
                        isSelected: selectedMode == mode
                    ) {
                        withAnimation {
                            selectedMode = mode
                        }
                    }
                }
            }
        }
    }

    // MARK: - Direction Selection

    private var directionSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Direction")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(FlashcardDirection.allCases, id: \.self) { direction in
                    DirectionRow(
                        direction: direction,
                        isSelected: selectedDirection == direction
                    ) {
                        withAnimation {
                            selectedDirection = direction
                        }
                    }
                }
            }
        }
    }

    // MARK: - Start Button

    private var startButton: some View {
        NavigationLink {
            if selectedMode == .flashcards {
                FlashcardDeckView(
                    moduleType: moduleTypeString,
                    direction: selectedDirection
                )
            } else {
                QuizView(moduleType: moduleTypeString)
            }
        } label: {
            HStack {
                Text("Commencer")
                    .font(.headline)

                Image(systemName: "arrow.right")
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppColors.primary)
            .cornerRadius(12)
        }
    }

    private var moduleTypeString: String {
        switch module {
        case .letters: return "letters"
        case .vowels: return "vowels"
        case .syllables: return "syllables"
        case .words: return "words"
        }
    }
}

// MARK: - Mode Button

struct ModeButton: View {
    let mode: ModuleSelectionView.ExerciseMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: mode.icon)
                    .font(.title2)

                Text(mode.rawValue)
                    .font(.subheadline.weight(.medium))

                Text(mode.description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? AppColors.primary.opacity(0.1) : Color(.systemBackground))
            .foregroundColor(isSelected ? AppColors.primary : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? AppColors.primary : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Direction Row

struct DirectionRow: View {
    let direction: FlashcardDirection
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: direction.icon)
                    .foregroundColor(isSelected ? AppColors.primary : .secondary)

                Text(direction.rawValue)
                    .foregroundColor(.primary)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.primary)
                }
            }
            .padding()
            .background(isSelected ? AppColors.primary.opacity(0.1) : Color(.systemBackground))
            .cornerRadius(12)
        }
    }
}

#Preview {
    NavigationStack {
        ModuleSelectionView(module: .letters)
    }
}
