import Foundation
import SwiftUI
import SwiftData

@MainActor
class ProgressViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var levelProgresses: [LevelProgressItem] = []
    @Published var overallStats: OverallStats = OverallStats(
        totalReviewed: 0,
        totalCorrect: 0,
        totalMastered: 0,
        currentStreak: 0
    )
    @Published var recentActivity: [ActivityItem] = []
    @Published var itemsToReview: Int = 0

    // MARK: - Computed Properties

    var currentLevel: Int {
        for progress in levelProgresses.reversed() {
            if progress.isUnlocked && !progress.isCompleted {
                return progress.level
            }
        }
        return levelProgresses.first { $0.isUnlocked }?.level ?? 1
    }

    var totalStars: Int {
        levelProgresses.reduce(0) { $0 + $1.stars }
    }

    var maxStars: Int {
        levelProgresses.count * 3
    }

    var completedLevels: Int {
        levelProgresses.filter { $0.isCompleted }.count
    }

    // MARK: - Data Loading

    func loadData(modelContext: ModelContext) {
        loadLevelProgresses(modelContext: modelContext)
        loadOverallStats()
        loadRecentActivity()
        calculateItemsToReview(modelContext: modelContext)
    }

    private func loadLevelProgresses(modelContext: ModelContext) {
        let levelInfos = DataService.shared.getLevelInfo()

        var items: [LevelProgressItem] = []

        for info in levelInfos {
            let progress = ProgressService.shared.getLevelProgress(level: info.level)

            items.append(LevelProgressItem(
                level: info.level,
                title: info.title,
                subtitle: info.subtitle,
                moduleType: info.moduleType,
                itemCount: info.itemCount,
                isUnlocked: progress?.isUnlocked ?? (info.level == 1),
                isCompleted: progress?.isCompleted ?? false,
                stars: progress?.stars ?? 0,
                bestScore: progress?.bestScore ?? 0
            ))
        }

        levelProgresses = items
    }

    private func loadOverallStats() {
        overallStats = ProgressService.shared.getOverallStats()
    }

    private func loadRecentActivity() {
        // Pour le MVP, generer quelques activites fictives
        // Dans une version complete, cela viendrait de la base de donnees
        recentActivity = []
    }

    private func calculateItemsToReview(modelContext: ModelContext) {
        var total = 0

        for type in [ItemType.letter, .vowel, .syllable, .word] {
            let progresses = ProgressService.shared.getAllProgress(for: type)
            let toReview = SpacedRepetitionService.shared.getItemsToReview(from: progresses)
            total += toReview.count
        }

        itemsToReview = total
    }

    // MARK: - Actions

    func refreshData(modelContext: ModelContext) {
        loadData(modelContext: modelContext)
    }
}

// MARK: - Supporting Types

struct LevelProgressItem: Identifiable {
    let id = UUID()
    let level: Int
    let title: String
    let subtitle: String
    let moduleType: String
    let itemCount: Int
    var isUnlocked: Bool
    var isCompleted: Bool
    var stars: Int
    var bestScore: Int

    var starsArray: [Bool] {
        (0..<3).map { $0 < stars }
    }

    var progressPercentage: Double {
        Double(bestScore) / 100.0
    }
}

struct ActivityItem: Identifiable {
    let id = UUID()
    let date: Date
    let type: ActivityType
    let details: String

    enum ActivityType {
        case quiz
        case flashcard
        case levelUp
        case achievement

        var icon: String {
            switch self {
            case .quiz: return "questionmark.circle"
            case .flashcard: return "rectangle.on.rectangle"
            case .levelUp: return "arrow.up.circle"
            case .achievement: return "star.circle"
            }
        }

        var color: Color {
            switch self {
            case .quiz: return .blue
            case .flashcard: return .green
            case .levelUp: return .orange
            case .achievement: return .yellow
            }
        }
    }
}
