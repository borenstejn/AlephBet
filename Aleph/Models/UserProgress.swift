import Foundation
import SwiftData

enum ItemType: String, Codable {
    case letter
    case vowel
    case syllable
    case word
}

@Model
class UserProgress {
    var itemId: UUID
    var itemType: String           // ItemType raw value
    var correctCount: Int
    var incorrectCount: Int
    var lastReviewed: Date
    var nextReviewDate: Date
    var easeFactor: Double         // Pour SR (défaut: 2.5)
    var interval: Int              // Jours jusqu'à prochaine révision
    var mastered: Bool             // true si interval > 21 jours

    init(
        itemId: UUID,
        itemType: ItemType,
        correctCount: Int = 0,
        incorrectCount: Int = 0,
        lastReviewed: Date = Date(),
        nextReviewDate: Date = Date(),
        easeFactor: Double = 2.5,
        interval: Int = 0,
        mastered: Bool = false
    ) {
        self.itemId = itemId
        self.itemType = itemType.rawValue
        self.correctCount = correctCount
        self.incorrectCount = incorrectCount
        self.lastReviewed = lastReviewed
        self.nextReviewDate = nextReviewDate
        self.easeFactor = easeFactor
        self.interval = interval
        self.mastered = mastered
    }

    var type: ItemType {
        ItemType(rawValue: itemType) ?? .letter
    }

    var totalAttempts: Int {
        correctCount + incorrectCount
    }

    var successRate: Double {
        guard totalAttempts > 0 else { return 0 }
        return Double(correctCount) / Double(totalAttempts)
    }
}

@Model
class LevelProgress {
    var level: Int
    var stars: Int                 // 0 à 3 étoiles
    var isUnlocked: Bool
    var isCompleted: Bool
    var bestScore: Int             // Meilleur score en pourcentage
    var attemptsCount: Int

    init(
        level: Int,
        stars: Int = 0,
        isUnlocked: Bool = false,
        isCompleted: Bool = false,
        bestScore: Int = 0,
        attemptsCount: Int = 0
    ) {
        self.level = level
        self.stars = stars
        self.isUnlocked = isUnlocked
        self.isCompleted = isCompleted
        self.bestScore = bestScore
        self.attemptsCount = attemptsCount
    }
}

@Model
class UserSettings {
    var defaultDirection: String   // "hebrewToPhonetic", "phoneticToHebrew", "mixed"
    var cardsPerSession: Int       // 10, 20, 30, ou 0 pour illimité
    var questionsPerQuiz: Int      // 10, 20, 30
    var autoPlayAudio: Bool
    var audioSpeed: String         // "slow", "normal"
    var quizTimer: Int             // 0 (désactivé), 10, 15, 20 secondes
    var dailyReminder: Bool
    var reminderTime: Date?
    var darkModePreference: String // "auto", "light", "dark"
    var soundEffectsEnabled: Bool
    var teacherModeEnabled: Bool   // Accès à tout le contenu

    init(
        defaultDirection: String = "hebrewToPhonetic",
        cardsPerSession: Int = 20,
        questionsPerQuiz: Int = 10,
        autoPlayAudio: Bool = true,
        audioSpeed: String = "normal",
        quizTimer: Int = 0,
        dailyReminder: Bool = false,
        reminderTime: Date? = nil,
        darkModePreference: String = "auto",
        soundEffectsEnabled: Bool = true,
        teacherModeEnabled: Bool = false
    ) {
        self.defaultDirection = defaultDirection
        self.cardsPerSession = cardsPerSession
        self.questionsPerQuiz = questionsPerQuiz
        self.autoPlayAudio = autoPlayAudio
        self.audioSpeed = audioSpeed
        self.quizTimer = quizTimer
        self.dailyReminder = dailyReminder
        self.reminderTime = reminderTime
        self.darkModePreference = darkModePreference
        self.soundEffectsEnabled = soundEffectsEnabled
        self.teacherModeEnabled = teacherModeEnabled
    }
}
