import Foundation

struct QuizResult: Identifiable, Codable {
    let id: UUID
    let date: Date
    let moduleType: String         // "letters", "vowels", "syllables", "words"
    let level: Int
    let totalQuestions: Int
    let correctAnswers: Int
    let timeSpent: TimeInterval    // Temps total en secondes
    let mistakes: [QuizMistake]

    var score: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalQuestions) * 100
    }

    var stars: Int {
        switch score {
        case 90...100: return 3
        case 70..<90: return 2
        case 50..<70: return 1
        default: return 0
        }
    }

    var passed: Bool {
        score >= 80
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        moduleType: String,
        level: Int,
        totalQuestions: Int,
        correctAnswers: Int,
        timeSpent: TimeInterval,
        mistakes: [QuizMistake] = []
    ) {
        self.id = id
        self.date = date
        self.moduleType = moduleType
        self.level = level
        self.totalQuestions = totalQuestions
        self.correctAnswers = correctAnswers
        self.timeSpent = timeSpent
        self.mistakes = mistakes
    }
}

struct QuizMistake: Identifiable, Codable {
    let id: UUID
    let itemId: UUID
    let question: String           // La question posée
    let correctAnswer: String      // La bonne réponse
    let userAnswer: String         // Ce que l'utilisateur a répondu

    init(
        id: UUID = UUID(),
        itemId: UUID,
        question: String,
        correctAnswer: String,
        userAnswer: String
    ) {
        self.id = id
        self.itemId = itemId
        self.question = question
        self.correctAnswer = correctAnswer
        self.userAnswer = userAnswer
    }
}
