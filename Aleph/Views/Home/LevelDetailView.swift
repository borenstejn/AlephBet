import SwiftUI

struct LevelDetailView: View {
    let level: LevelProgressItem

    @State private var selectedMode: ExerciseMode = .flashcards

    enum ExerciseMode: String, CaseIterable {
        case flashcards = "Flashcards"
        case quiz = "Quiz"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Level header
                levelHeader

                // Progress info
                progressSection

                // Items preview
                itemsPreview

                // Mode selection and start
                actionSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Niveau \(level.level)")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Level Header

    private var levelHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 80, height: 80)

                Text("\(level.level)")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }

            Text(level.title)
                .font(.title2.bold())

            Text(level.subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)

            // Stars
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: level.starsArray[index] ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundColor(.yellow)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }

    // MARK: - Progress Section

    private var progressSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Progression")
                    .font(.headline)
                Spacer()
                Text("\(level.bestScore)%")
                    .font(.headline)
                    .foregroundColor(AppColors.primary)
            }

            ProgressView(value: level.progressPercentage)
                .tint(progressColor)

            HStack {
                Label("\(level.itemCount) elements", systemImage: "square.stack.3d.up")
                Spacer()
                if level.isCompleted {
                    Label("Complete", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    private var progressColor: Color {
        switch level.bestScore {
        case 80...100: return .green
        case 50..<80: return .orange
        default: return .red
        }
    }

    // MARK: - Items Preview

    private var itemsPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contenu")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(previewItems, id: \.id) { item in
                        ItemPreviewCard(item: item)
                    }
                }
            }
        }
    }

    private var previewItems: [FlashcardItem] {
        let items = DataService.shared.getFlashcardItems(for: level.moduleType, level: level.level)
        return Array(items.prefix(6))
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(spacing: 12) {
            // Mode picker
            Picker("Mode", selection: $selectedMode) {
                ForEach(ExerciseMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            // Start button
            NavigationLink {
                if selectedMode == .flashcards {
                    FlashcardDeckView(
                        moduleType: level.moduleType,
                        level: level.level
                    )
                } else {
                    QuizView(
                        moduleType: level.moduleType,
                        level: level.level
                    )
                }
            } label: {
                HStack {
                    Text(selectedMode == .flashcards ? "Reviser" : "Commencer le quiz")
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
    }
}

// MARK: - Item Preview Card

struct ItemPreviewCard: View {
    let item: FlashcardItem

    var body: some View {
        VStack(spacing: 4) {
            Text(item.hebrewText)
                .font(.system(size: 32))

            Text(item.phoneticText)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 60, height: 70)
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    NavigationStack {
        LevelDetailView(level: LevelProgressItem(
            level: 1,
            title: "Lettres de base",
            subtitle: "א a י",
            moduleType: "letters",
            itemCount: 10,
            isUnlocked: true,
            isCompleted: true,
            stars: 2,
            bestScore: 85
        ))
    }
}
