import Foundation
import SwiftData

/// Service pour la repetition espacee basee sur l'algorithme SM-2
class SpacedRepetitionService {
    static let shared = SpacedRepetitionService()

    private init() {}

    /// Qualite de la reponse (0-5)
    /// 0 - Echec total, aucune memoire
    /// 1 - Reponse incorrecte, mais rappel apres avoir vu la reponse
    /// 2 - Reponse incorrecte, mais facile a retenir
    /// 3 - Reponse correcte avec difficulte
    /// 4 - Reponse correcte apres hesitation
    /// 5 - Reponse parfaite, sans hesitation
    enum ResponseQuality: Int {
        case blackout = 0
        case incorrectRemembered = 1
        case incorrectEasy = 2
        case correctDifficult = 3
        case correctHesitant = 4
        case perfect = 5

        var isCorrect: Bool {
            return self.rawValue >= 3
        }
    }

    /// Calcule la prochaine date de revision et met a jour les parametres
    func calculateNextReview(
        progress: UserProgress,
        quality: ResponseQuality
    ) -> (nextDate: Date, newInterval: Int, newEaseFactor: Double) {
        let q = Double(quality.rawValue)
        var easeFactor = progress.easeFactor
        var interval = progress.interval

        // Mise a jour du facteur de facilite selon SM-2
        // EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
        easeFactor = easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))

        // Le facteur de facilite ne peut pas descendre en dessous de 1.3
        easeFactor = max(1.3, easeFactor)

        if quality.isCorrect {
            // Reponse correcte
            switch progress.interval {
            case 0:
                interval = 1
            case 1:
                interval = 6
            default:
                interval = Int(Double(interval) * easeFactor)
            }
        } else {
            // Reponse incorrecte - recommencer
            interval = 0
        }

        // Limiter l'intervalle maximum a 365 jours
        interval = min(interval, 365)

        let nextDate = Calendar.current.date(byAdding: .day, value: max(interval, 1), to: Date()) ?? Date()

        return (nextDate, interval, easeFactor)
    }

    /// Met a jour la progression apres une reponse
    func updateProgress(
        progress: UserProgress,
        isCorrect: Bool,
        difficulty: ResponseQuality? = nil
    ) {
        let quality = difficulty ?? (isCorrect ? .correctHesitant : .incorrectRemembered)

        if isCorrect {
            progress.correctCount += 1
        } else {
            progress.incorrectCount += 1
        }

        let result = calculateNextReview(progress: progress, quality: quality)

        progress.lastReviewed = Date()
        progress.nextReviewDate = result.nextDate
        progress.interval = result.newInterval
        progress.easeFactor = result.newEaseFactor
        progress.mastered = result.newInterval > 21
    }

    /// Determine si un item doit etre revise
    func needsReview(_ progress: UserProgress) -> Bool {
        return progress.nextReviewDate <= Date()
    }

    /// Filtre les items qui necessitent une revision
    func getItemsToReview(from progresses: [UserProgress]) -> [UserProgress] {
        return progresses.filter { needsReview($0) }
            .sorted { $0.nextReviewDate < $1.nextReviewDate }
    }

    /// Obtient les items prioritaires a reviser
    func getPriorityItems(from progresses: [UserProgress], limit: Int = 20) -> [UserProgress] {
        let toReview = getItemsToReview(from: progresses)
        return Array(toReview.prefix(limit))
    }

    /// Calcule le score de retention estime pour un item
    func estimatedRetention(_ progress: UserProgress) -> Double {
        guard progress.totalAttempts > 0 else { return 0.5 }

        let daysSinceReview = Calendar.current.dateComponents(
            [.day],
            from: progress.lastReviewed,
            to: Date()
        ).day ?? 0

        // Formule simplifiee de courbe d'oubli
        let retention = exp(-Double(daysSinceReview) / (Double(progress.interval) * progress.easeFactor))

        return min(1.0, max(0.0, retention))
    }
}

// MARK: - Extension pour les statistiques
extension SpacedRepetitionService {
    struct ReviewStats {
        let totalItems: Int
        let masteredItems: Int
        let dueItems: Int
        let averageEaseFactor: Double
        let averageSuccessRate: Double
    }

    func calculateStats(from progresses: [UserProgress]) -> ReviewStats {
        guard !progresses.isEmpty else {
            return ReviewStats(
                totalItems: 0,
                masteredItems: 0,
                dueItems: 0,
                averageEaseFactor: 2.5,
                averageSuccessRate: 0
            )
        }

        let masteredCount = progresses.filter { $0.mastered }.count
        let dueCount = progresses.filter { needsReview($0) }.count
        let avgEF = progresses.map { $0.easeFactor }.reduce(0, +) / Double(progresses.count)
        let avgSuccess = progresses.map { $0.successRate }.reduce(0, +) / Double(progresses.count)

        return ReviewStats(
            totalItems: progresses.count,
            masteredItems: masteredCount,
            dueItems: dueCount,
            averageEaseFactor: avgEF,
            averageSuccessRate: avgSuccess
        )
    }
}
