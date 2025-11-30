import SwiftUI
import SwiftData

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ProgressViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Overall stats
                overallStatsCard

                // Streak
                streakCard

                // Modules progress
                modulesProgress

                // Level progress
                levelProgressSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Progression")
        .onAppear {
            viewModel.loadData(modelContext: modelContext)
        }
        .refreshable {
            viewModel.refreshData(modelContext: modelContext)
        }
    }

    // MARK: - Overall Stats Card

    private var overallStatsCard: some View {
        VStack(spacing: 16) {
            Text("Statistiques globales")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 20) {
                StatCircle(
                    value: viewModel.overallStats.totalReviewed,
                    label: "Revisions",
                    color: AppColors.primary
                )

                StatCircle(
                    value: Int(viewModel.overallStats.successRate),
                    label: "% Reussite",
                    color: .green
                )

                StatCircle(
                    value: viewModel.overallStats.totalMastered,
                    label: "Maitrises",
                    color: AppColors.secondary
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }

    // MARK: - Streak Card

    private var streakCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 44))
                .foregroundColor(.orange)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(viewModel.overallStats.currentStreak) jours")
                    .font(.title.bold())

                Text("Serie en cours")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if viewModel.overallStats.currentStreak >= 7 {
                Image(systemName: "medal.fill")
                    .font(.title)
                    .foregroundColor(.yellow)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.orange.opacity(0.1), .yellow.opacity(0.1)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(16)
    }

    // MARK: - Modules Progress

    private var modulesProgress: some View {
        VStack(spacing: 12) {
            Text("Par module")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                ModuleProgressCard(
                    title: "Lettres",
                    icon: "character",
                    progress: calculateModuleProgress(for: .letter),
                    color: .blue
                )

                ModuleProgressCard(
                    title: "Voyelles",
                    icon: "textformat",
                    progress: calculateModuleProgress(for: .vowel),
                    color: .purple
                )
            }

            HStack(spacing: 12) {
                ModuleProgressCard(
                    title: "Syllabes",
                    icon: "text.word.spacing",
                    progress: calculateModuleProgress(for: .syllable),
                    color: .green
                )

                ModuleProgressCard(
                    title: "Mots",
                    icon: "text.book.closed",
                    progress: calculateModuleProgress(for: .word),
                    color: .orange
                )
            }
        }
    }

    private func calculateModuleProgress(for type: ItemType) -> Double {
        let progresses = ProgressService.shared.getAllProgress(for: type)
        guard !progresses.isEmpty else { return 0 }

        let masteredCount = progresses.filter { $0.mastered }.count
        return Double(masteredCount) / Double(progresses.count)
    }

    // MARK: - Level Progress Section

    private var levelProgressSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Niveaux")
                    .font(.headline)

                Spacer()

                Text("\(viewModel.completedLevels)/\(viewModel.levelProgresses.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(AppColors.primary)
                        .frame(
                            width: geometry.size.width * CGFloat(viewModel.completedLevels) / CGFloat(max(viewModel.levelProgresses.count, 1)),
                            height: 8
                        )
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)

            // Level indicators
            HStack(spacing: 0) {
                ForEach(viewModel.levelProgresses) { level in
                    LevelIndicator(level: level)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Stat Circle

struct StatCircle: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 4)
                    .frame(width: 60, height: 60)

                Text("\(value)")
                    .font(.title3.bold())
                    .foregroundColor(color)
            }

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Module Progress Card

struct ModuleProgressCard: View {
    let title: String
    let icon: String
    let progress: Double
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)

                Text(title)
                    .font(.subheadline.weight(.medium))

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.caption.bold())
                    .foregroundColor(color)
            }

            ProgressView(value: progress)
                .tint(color)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Level Indicator

struct LevelIndicator: View {
    let level: LevelProgressItem

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(circleColor)
                    .frame(width: 24, height: 24)

                if level.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                } else if level.isUnlocked {
                    Text("\(level.level)")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.white)
                }
            }

            if level.isCompleted {
                HStack(spacing: 1) {
                    ForEach(0..<level.stars, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: 6))
                            .foregroundColor(.yellow)
                    }
                }
            }
        }
    }

    private var circleColor: Color {
        if level.isCompleted {
            return .green
        } else if level.isUnlocked {
            return AppColors.primary
        }
        return .gray.opacity(0.5)
    }
}

#Preview {
    NavigationStack {
        ProgressDashboardView()
    }
}
