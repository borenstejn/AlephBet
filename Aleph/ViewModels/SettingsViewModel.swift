import Foundation
import SwiftUI
import SwiftData

@MainActor
class SettingsViewModel: ObservableObject {
    // MARK: - Published Properties

    // Direction par defaut
    @Published var defaultDirection: FlashcardDirection = .hebrewToPhonetic {
        didSet { saveSettings() }
    }

    // Session
    @Published var cardsPerSession: Int = 20 {
        didSet { saveSettings() }
    }
    @Published var questionsPerQuiz: Int = 10 {
        didSet { saveSettings() }
    }

    // Audio
    @Published var autoPlayAudio: Bool = true {
        didSet { saveSettings() }
    }
    @Published var audioSpeed: AudioService.AudioSpeed = .normal {
        didSet {
            AudioService.shared.setSpeed(audioSpeed)
            saveSettings()
        }
    }

    // Quiz
    @Published var quizTimer: Int = 0 {
        didSet { saveSettings() }
    }

    // Notifications
    @Published var dailyReminder: Bool = false {
        didSet { saveSettings() }
    }
    @Published var reminderTime: Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date() {
        didSet { saveSettings() }
    }

    // Apparence
    @Published var darkModePreference: DarkModePreference = .auto {
        didSet { saveSettings() }
    }
    @Published var soundEffectsEnabled: Bool = true {
        didSet { saveSettings() }
    }

    // Mode enseignant
    @Published var teacherModeEnabled: Bool = false {
        didSet { saveSettings() }
    }

    // MARK: - Options Arrays

    let cardsPerSessionOptions = [10, 20, 30, 0] // 0 = illimite
    let questionsPerQuizOptions = [10, 20, 30]
    let quizTimerOptions = [0, 10, 15, 20] // 0 = desactive

    // MARK: - Initialization

    init() {
        loadSettings()
    }

    // MARK: - Persistence

    private func loadSettings() {
        let defaults = UserDefaults.standard

        if let directionRaw = defaults.string(forKey: "defaultDirection"),
           let direction = FlashcardDirection(rawValue: directionRaw) {
            defaultDirection = direction
        }

        cardsPerSession = defaults.object(forKey: "cardsPerSession") as? Int ?? 20
        questionsPerQuiz = defaults.object(forKey: "questionsPerQuiz") as? Int ?? 10
        autoPlayAudio = defaults.object(forKey: "autoPlayAudio") as? Bool ?? true

        if let speedRaw = defaults.string(forKey: "audioSpeed"),
           let speed = AudioService.AudioSpeed(rawValue: speedRaw) {
            audioSpeed = speed
        }

        quizTimer = defaults.object(forKey: "quizTimer") as? Int ?? 0
        dailyReminder = defaults.bool(forKey: "dailyReminder")

        if let reminderDate = defaults.object(forKey: "reminderTime") as? Date {
            reminderTime = reminderDate
        }

        if let darkModeRaw = defaults.string(forKey: "darkModePreference"),
           let darkMode = DarkModePreference(rawValue: darkModeRaw) {
            darkModePreference = darkMode
        }

        soundEffectsEnabled = defaults.object(forKey: "soundEffectsEnabled") as? Bool ?? true
        teacherModeEnabled = defaults.bool(forKey: "teacherModeEnabled")
    }

    private func saveSettings() {
        let defaults = UserDefaults.standard

        defaults.set(defaultDirection.rawValue, forKey: "defaultDirection")
        defaults.set(cardsPerSession, forKey: "cardsPerSession")
        defaults.set(questionsPerQuiz, forKey: "questionsPerQuiz")
        defaults.set(autoPlayAudio, forKey: "autoPlayAudio")
        defaults.set(audioSpeed.rawValue, forKey: "audioSpeed")
        defaults.set(quizTimer, forKey: "quizTimer")
        defaults.set(dailyReminder, forKey: "dailyReminder")
        defaults.set(reminderTime, forKey: "reminderTime")
        defaults.set(darkModePreference.rawValue, forKey: "darkModePreference")
        defaults.set(soundEffectsEnabled, forKey: "soundEffectsEnabled")
        defaults.set(teacherModeEnabled, forKey: "teacherModeEnabled")
    }

    // MARK: - Actions

    func resetProgress() {
        ProgressService.shared.resetAllProgress()
    }

    func cardsPerSessionLabel(_ value: Int) -> String {
        value == 0 ? "Illimite" : "\(value)"
    }

    func quizTimerLabel(_ value: Int) -> String {
        value == 0 ? "Desactive" : "\(value)s"
    }
}

// MARK: - Supporting Types

enum DarkModePreference: String, CaseIterable {
    case auto = "auto"
    case light = "light"
    case dark = "dark"

    var displayName: String {
        switch self {
        case .auto: return "Automatique"
        case .light: return "Clair"
        case .dark: return "Sombre"
        }
    }

    var icon: String {
        switch self {
        case .auto: return "circle.lefthalf.filled"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .auto: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
