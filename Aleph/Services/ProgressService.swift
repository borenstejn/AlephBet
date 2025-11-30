import Foundation
import SwiftData

/// Service pour gerer la progression de l'utilisateur
@MainActor
class ProgressService: ObservableObject {
    static let shared = ProgressService()

    @Published var currentStreak: Int = 0
    @Published var totalCardsReviewed: Int = 0
    @Published var masteredItems: Int = 0

    private var modelContext: ModelContext?

    private init() {}

    func configure(with modelContext: ModelContext) {
        self.modelContext = modelContext
        loadStats()
    }

    // MARK: - User Progress Management

    func getProgress(for itemId: UUID, type: ItemType) -> UserProgress? {
        guard let context = modelContext else { return nil }

        let typeString = type.rawValue
        let predicate = #Predicate<UserProgress> { progress in
            progress.itemId == itemId && progress.itemType == typeString
        }

        let descriptor = FetchDescriptor<UserProgress>(predicate: predicate)

        do {
            let results = try context.fetch(descriptor)
            return results.first
        } catch {
            print("ProgressService: Error fetching progress: \(error)")
            return nil
        }
    }

    func getOrCreateProgress(for itemId: UUID, type: ItemType) -> UserProgress {
        if let existing = getProgress(for: itemId, type: type) {
            return existing
        }

        let newProgress = UserProgress(itemId: itemId, itemType: type)
        modelContext?.insert(newProgress)
        return newProgress
    }

    func recordAnswer(for itemId: UUID, type: ItemType, isCorrect: Bool) {
        let progress = getOrCreateProgress(for: itemId, type: type)
        SpacedRepetitionService.shared.updateProgress(progress: progress, isCorrect: isCorrect)

        totalCardsReviewed += 1
        if progress.mastered {
            masteredItems += 1
        }

        saveContext()
    }

    // MARK: - Level Progress

    func getLevelProgress(level: Int) -> LevelProgress? {
        guard let context = modelContext else { return nil }

        let predicate = #Predicate<LevelProgress> { progress in
            progress.level == level
        }

        let descriptor = FetchDescriptor<LevelProgress>(predicate: predicate)

        do {
            let results = try context.fetch(descriptor)
            return results.first
        } catch {
            print("ProgressService: Error fetching level progress: \(error)")
            return nil
        }
    }

    func getOrCreateLevelProgress(level: Int) -> LevelProgress {
        if let existing = getLevelProgress(level: level) {
            return existing
        }

        let newProgress = LevelProgress(level: level, isUnlocked: level == 1)
        modelContext?.insert(newProgress)
        return newProgress
    }

    func unlockLevel(_ level: Int) {
        let progress = getOrCreateLevelProgress(level: level)
        progress.isUnlocked = true
        saveContext()
    }

    func updateLevelScore(level: Int, score: Int) {
        let progress = getOrCreateLevelProgress(level: level)
        progress.attemptsCount += 1

        if score > progress.bestScore {
            progress.bestScore = score
        }

        // Calculer les etoiles
        progress.stars = calculateStars(score: score)

        // Marquer comme complete si score >= 80%
        if score >= 80 {
            progress.isCompleted = true

            // Debloquer le niveau suivant
            if level < 10 {
                unlockLevel(level + 1)
            }
        }

        saveContext()
    }

    func isLevelUnlocked(_ level: Int) -> Bool {
        if level == 1 { return true }
        return getLevelProgress(level: level)?.isUnlocked ?? false
    }

    // MARK: - Statistics

    func getAllProgress(for type: ItemType) -> [UserProgress] {
        guard let context = modelContext else { return [] }

        let typeString = type.rawValue
        let predicate = #Predicate<UserProgress> { progress in
            progress.itemType == typeString
        }

        let descriptor = FetchDescriptor<UserProgress>(predicate: predicate)

        do {
            return try context.fetch(descriptor)
        } catch {
            print("ProgressService: Error fetching all progress: \(error)")
            return []
        }
    }

    func getOverallStats() -> OverallStats {
        var totalCorrect = 0
        var totalIncorrect = 0
        var totalMastered = 0

        for type in [ItemType.letter, .vowel, .syllable, .word] {
            let progresses = getAllProgress(for: type)
            for progress in progresses {
                totalCorrect += progress.correctCount
                totalIncorrect += progress.incorrectCount
                if progress.mastered {
                    totalMastered += 1
                }
            }
        }

        return OverallStats(
            totalReviewed: totalCorrect + totalIncorrect,
            totalCorrect: totalCorrect,
            totalMastered: totalMastered,
            currentStreak: currentStreak
        )
    }

    // MARK: - Streak Management

    func updateStreak() {
        let lastStudyDate = UserDefaults.standard.object(forKey: "lastStudyDate") as? Date
        let today = Calendar.current.startOfDay(for: Date())

        if let lastDate = lastStudyDate {
            let lastDay = Calendar.current.startOfDay(for: lastDate)
            let daysDiff = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if daysDiff == 1 {
                // Jour consecutif
                currentStreak += 1
            } else if daysDiff > 1 {
                // Streak casse
                currentStreak = 1
            }
            // Si daysDiff == 0, meme jour, on ne change rien
        } else {
            // Premier jour
            currentStreak = 1
        }

        UserDefaults.standard.set(today, forKey: "lastStudyDate")
        UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
    }

    // MARK: - Private Helpers

    private func calculateStars(score: Int) -> Int {
        switch score {
        case 90...100: return 3
        case 70..<90: return 2
        case 50..<70: return 1
        default: return 0
        }
    }

    private func loadStats() {
        currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        totalCardsReviewed = UserDefaults.standard.integer(forKey: "totalCardsReviewed")
    }

    private func saveContext() {
        do {
            try modelContext?.save()
        } catch {
            print("ProgressService: Error saving context: \(error)")
        }
    }

    // MARK: - Reset

    func resetAllProgress() {
        guard let context = modelContext else { return }

        // Supprimer tous les UserProgress
        do {
            try context.delete(model: UserProgress.self)
            try context.delete(model: LevelProgress.self)
            try context.save()
        } catch {
            print("ProgressService: Error resetting progress: \(error)")
        }

        // Reset UserDefaults
        UserDefaults.standard.removeObject(forKey: "lastStudyDate")
        UserDefaults.standard.removeObject(forKey: "currentStreak")
        UserDefaults.standard.removeObject(forKey: "totalCardsReviewed")

        currentStreak = 0
        totalCardsReviewed = 0
        masteredItems = 0
    }
}

struct OverallStats {
    let totalReviewed: Int
    let totalCorrect: Int
    let totalMastered: Int
    let currentStreak: Int

    var successRate: Double {
        guard totalReviewed > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalReviewed) * 100
    }
}
