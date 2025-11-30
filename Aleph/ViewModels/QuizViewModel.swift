import Foundation
import SwiftUI

enum QuizQuestionType: CaseIterable {
    case identification      // Comment se prononce cette lettre ?
    case association         // Quelle lettre correspond a ce son ?
    case reading             // Comment se lit ce mot ?
    case writing             // Quel mot correspond a cette prononciation ?

    var questionPrefix: String {
        switch self {
        case .identification:
            return "Comment se prononce"
        case .association:
            return "Quelle lettre correspond au son"
        case .reading:
            return "Comment se lit"
        case .writing:
            return "Quel mot correspond a"
        }
    }
}

struct QuizQuestion: Identifiable {
    let id = UUID()
    let item: FlashcardItem
    let type: QuizQuestionType
    let questionText: String
    let displayText: String      // Ce qui est affiche (hebreu ou phonetique)
    let correctAnswer: String
    let options: [String]
    var selectedAnswer: String?
    var isAnswered: Bool = false

    var isCorrect: Bool {
        selectedAnswer == correctAnswer
    }
}

@MainActor
class QuizViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var questions: [QuizQuestion] = []
    @Published var currentQuestionIndex: Int = 0
    @Published var selectedAnswer: String? = nil
    @Published var isAnswerRevealed: Bool = false
    @Published var isQuizComplete: Bool = false
    @Published var showFeedback: Bool = false

    // Timer
    @Published var timeRemaining: Int = 0
    @Published var timerEnabled: Bool = false
    private var timer: Timer?

    // MARK: - Properties
    private var moduleType: String = "letters"
    private var level: Int? = nil
    private var allItems: [FlashcardItem] = []
    private var startTime: Date = Date()

    // MARK: - Computed Properties

    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex >= 0 && currentQuestionIndex < questions.count else {
            return nil
        }
        return questions[currentQuestionIndex]
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(questions.count)
    }

    var progressText: String {
        "\(currentQuestionIndex + 1) / \(questions.count)"
    }

    var correctCount: Int {
        questions.filter { $0.isCorrect }.count
    }

    var incorrectCount: Int {
        questions.filter { $0.isAnswered && !$0.isCorrect }.count
    }

    var score: Int {
        guard !questions.isEmpty else { return 0 }
        return Int(Double(correctCount) / Double(questions.count) * 100)
    }

    var stars: Int {
        switch score {
        case 90...100: return 3
        case 70..<90: return 2
        case 50..<70: return 1
        default: return 0
        }
    }

    var mistakes: [QuizQuestion] {
        questions.filter { $0.isAnswered && !$0.isCorrect }
    }

    var timeSpent: TimeInterval {
        Date().timeIntervalSince(startTime)
    }

    // MARK: - Initialization

    func startQuiz(moduleType: String, level: Int? = nil, questionCount: Int = 10, timerSeconds: Int = 0) {
        self.moduleType = moduleType
        self.level = level
        self.startTime = Date()

        // Charger les items
        allItems = DataService.shared.getFlashcardItems(for: moduleType, level: level)

        guard !allItems.isEmpty else {
            print("QuizViewModel: No items found for \(moduleType)")
            return
        }

        // Generer les questions
        generateQuestions(count: min(questionCount, allItems.count))

        // Configurer le timer
        timerEnabled = timerSeconds > 0
        timeRemaining = timerSeconds

        // Reset state
        currentQuestionIndex = 0
        selectedAnswer = nil
        isAnswerRevealed = false
        isQuizComplete = false
        showFeedback = false
    }

    private func generateQuestions(count: Int) {
        var generatedQuestions: [QuizQuestion] = []
        var usedItems = Set<UUID>()

        let shuffledItems = allItems.shuffled()

        for item in shuffledItems {
            guard generatedQuestions.count < count else { break }
            guard !usedItems.contains(item.id) else { continue }

            usedItems.insert(item.id)

            // Generer les mauvaises reponses
            let wrongAnswers = generateWrongAnswers(for: item, count: 3)

            // Determiner le type de question
            let questionType: QuizQuestionType = Bool.random() ? .identification : .association

            let question: QuizQuestion
            var allOptions: [String]

            if questionType == .identification {
                // Afficher l'hebreu, demander la phonetique
                allOptions = wrongAnswers.map { $0.phoneticText } + [item.phoneticText]
                question = QuizQuestion(
                    item: item,
                    type: questionType,
                    questionText: "Comment se prononce ce caractere ?",
                    displayText: item.hebrewText,
                    correctAnswer: item.phoneticText,
                    options: allOptions.shuffled()
                )
            } else {
                // Afficher la phonetique, demander l'hebreu
                allOptions = wrongAnswers.map { $0.hebrewText } + [item.hebrewText]
                question = QuizQuestion(
                    item: item,
                    type: questionType,
                    questionText: "Quel caractere correspond a ce son ?",
                    displayText: item.phoneticText,
                    correctAnswer: item.hebrewText,
                    options: allOptions.shuffled()
                )
            }

            generatedQuestions.append(question)
        }

        questions = generatedQuestions
    }

    private func generateWrongAnswers(for item: FlashcardItem, count: Int) -> [FlashcardItem] {
        var wrongAnswers: [FlashcardItem] = []
        let otherItems = allItems.filter { $0.id != item.id }

        for wrongItem in otherItems.shuffled() {
            guard wrongAnswers.count < count else { break }

            // Eviter les doublons de phonetique
            if !wrongAnswers.contains(where: { $0.phoneticText == wrongItem.phoneticText }) {
                wrongAnswers.append(wrongItem)
            }
        }

        return wrongAnswers
    }

    // MARK: - Quiz Flow

    func selectAnswer(_ answer: String) {
        guard !isAnswerRevealed else { return }

        selectedAnswer = answer
        stopTimer()
    }

    func revealAnswer() {
        guard let answer = selectedAnswer else { return }

        isAnswerRevealed = true
        showFeedback = true

        // Mettre a jour la question
        questions[currentQuestionIndex].selectedAnswer = answer
        questions[currentQuestionIndex].isAnswered = true

        // Enregistrer la progression
        if let item = currentQuestion?.item {
            ProgressService.shared.recordAnswer(
                for: item.id,
                type: item.itemType,
                isCorrect: currentQuestion?.isCorrect ?? false
            )
        }

        // Feedback haptique
        let generator = UIImpactFeedbackGenerator(style: currentQuestion?.isCorrect == true ? .light : .medium)
        generator.impactOccurred()
    }

    func nextQuestion() {
        guard currentQuestionIndex < questions.count - 1 else {
            endQuiz()
            return
        }

        withAnimation {
            currentQuestionIndex += 1
            selectedAnswer = nil
            isAnswerRevealed = false
            showFeedback = false
        }

        if timerEnabled {
            startTimer()
        }
    }

    func endQuiz() {
        stopTimer()
        isQuizComplete = true

        // Mettre a jour la progression du niveau
        if let level = level {
            ProgressService.shared.updateLevelScore(level: level, score: score)
        }
    }

    func restartQuiz() {
        startQuiz(
            moduleType: moduleType,
            level: level,
            questionCount: questions.count,
            timerSeconds: timerEnabled ? timeRemaining : 0
        )
    }

    // MARK: - Timer

    func startTimer() {
        guard timerEnabled && timeRemaining > 0 else { return }

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard timeRemaining > 0 else {
            timeUp()
            return
        }
        timeRemaining -= 1
    }

    private func timeUp() {
        stopTimer()
        if !isAnswerRevealed {
            // Reponse automatique incorrecte
            selectedAnswer = ""
            revealAnswer()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Audio

    func playCurrentQuestionAudio() {
        guard let question = currentQuestion else { return }
        AudioService.shared.speak(question.item)
    }
}
