import Foundation
import SwiftUI

enum FlashcardDirection: String, CaseIterable {
    case hebrewToPhonetic = "Hebreu → Phonetique"
    case phoneticToHebrew = "Phonetique → Hebreu"
    case mixed = "Mixte"

    var icon: String {
        switch self {
        case .hebrewToPhonetic: return "arrow.right"
        case .phoneticToHebrew: return "arrow.left"
        case .mixed: return "arrow.left.arrow.right"
        }
    }
}

@MainActor
class FlashcardViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var cards: [FlashcardItem] = []
    @Published var currentIndex: Int = 0
    @Published var isFlipped: Bool = false
    @Published var direction: FlashcardDirection = .hebrewToPhonetic
    @Published var isSessionComplete: Bool = false
    @Published var shuffled: Bool = false

    // Statistics for the session
    @Published var knownCount: Int = 0
    @Published var toReviewCount: Int = 0

    // MARK: - Private Properties
    private var moduleType: String = "letters"
    private var level: Int? = nil
    private var originalOrder: [FlashcardItem] = []

    // MARK: - Computed Properties

    var currentCard: FlashcardItem? {
        guard currentIndex >= 0 && currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    var progressText: String {
        "\(currentIndex + 1) / \(cards.count)"
    }

    var frontText: String {
        guard let card = currentCard else { return "" }
        switch direction {
        case .hebrewToPhonetic:
            return card.hebrewText
        case .phoneticToHebrew:
            return card.phoneticText
        case .mixed:
            // Alterne selon l'index
            return currentIndex % 2 == 0 ? card.hebrewText : card.phoneticText
        }
    }

    var backText: String {
        guard let card = currentCard else { return "" }
        switch direction {
        case .hebrewToPhonetic:
            return card.phoneticText
        case .phoneticToHebrew:
            return card.hebrewText
        case .mixed:
            return currentIndex % 2 == 0 ? card.phoneticText : card.hebrewText
        }
    }

    var isFrontHebrew: Bool {
        switch direction {
        case .hebrewToPhonetic:
            return true
        case .phoneticToHebrew:
            return false
        case .mixed:
            return currentIndex % 2 == 0
        }
    }

    var cardName: String {
        currentCard?.name ?? ""
    }

    var cardDetails: String {
        currentCard?.details ?? ""
    }

    // MARK: - Initialization

    func loadCards(moduleType: String, level: Int? = nil, limit: Int = 0) {
        self.moduleType = moduleType
        self.level = level

        var items = DataService.shared.getFlashcardItems(for: moduleType, level: level)

        if limit > 0 && items.count > limit {
            items = Array(items.prefix(limit))
        }

        self.originalOrder = items
        self.cards = items
        self.currentIndex = 0
        self.isFlipped = false
        self.isSessionComplete = false
        self.knownCount = 0
        self.toReviewCount = 0
    }

    // MARK: - Navigation

    func flipCard() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isFlipped.toggle()
        }
    }

    func nextCard() {
        guard currentIndex < cards.count - 1 else {
            isSessionComplete = true
            return
        }

        withAnimation(.easeInOut(duration: 0.3)) {
            currentIndex += 1
            isFlipped = false
        }
    }

    func previousCard() {
        guard currentIndex > 0 else { return }

        withAnimation(.easeInOut(duration: 0.3)) {
            currentIndex -= 1
            isFlipped = false
        }
    }

    func markAsKnown() {
        knownCount += 1

        // Enregistrer la progression
        if let card = currentCard {
            ProgressService.shared.recordAnswer(
                for: card.id,
                type: card.itemType,
                isCorrect: true
            )
        }

        nextCard()
    }

    func markToReview() {
        toReviewCount += 1

        // Enregistrer la progression
        if let card = currentCard {
            ProgressService.shared.recordAnswer(
                for: card.id,
                type: card.itemType,
                isCorrect: false
            )
        }

        nextCard()
    }

    // MARK: - Session Control

    func shuffle() {
        cards.shuffle()
        shuffled = true
        resetSession()
    }

    func resetOrder() {
        cards = originalOrder
        shuffled = false
        resetSession()
    }

    func resetSession() {
        currentIndex = 0
        isFlipped = false
        isSessionComplete = false
        knownCount = 0
        toReviewCount = 0
    }

    func setDirection(_ newDirection: FlashcardDirection) {
        direction = newDirection
        isFlipped = false
    }

    // MARK: - Audio

    func playAudio() {
        guard let card = currentCard else { return }
        AudioService.shared.speak(card)
    }
}
