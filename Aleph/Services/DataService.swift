import Foundation

/// Service pour charger les données depuis les fichiers JSON
class DataService {
    static let shared = DataService()

    private var letters: [Letter] = []
    private var vowels: [Vowel] = []
    private var syllables: [Syllable] = []
    private var words: [Word] = []

    private init() {
        loadAllData()
    }

    // MARK: - Public Accessors

    func getLetters() -> [Letter] {
        return letters
    }

    func getLetters(forLevel level: Int) -> [Letter] {
        return letters.filter { $0.level == level }
    }

    func getLetters(upToLevel level: Int) -> [Letter] {
        return letters.filter { $0.level <= level }
    }

    func getVowels() -> [Vowel] {
        return vowels
    }

    func getVowels(forLevel level: Int) -> [Vowel] {
        return vowels.filter { $0.level == level }
    }

    func getVowels(upToLevel level: Int) -> [Vowel] {
        return vowels.filter { $0.level <= level }
    }

    func getSyllables() -> [Syllable] {
        return syllables
    }

    func getSyllables(forLevel level: Int) -> [Syllable] {
        return syllables.filter { $0.level == level }
    }

    func getWords() -> [Word] {
        return words
    }

    func getWords(forLevel level: Int) -> [Word] {
        return words.filter { $0.level == level }
    }

    func getWords(forCategory category: WordCategory) -> [Word] {
        return words.filter { $0.category == category }
    }

    // MARK: - Flashcard Items

    func getFlashcardItems(for moduleType: String, level: Int? = nil) -> [FlashcardItem] {
        switch moduleType {
        case "letters":
            let items = level != nil ? getLetters(upToLevel: level!) : letters
            return items.map { FlashcardItem.letter($0) }
        case "vowels":
            let items = level != nil ? getVowels(upToLevel: level!) : vowels
            return items.map { FlashcardItem.vowel($0) }
        case "syllables":
            let items = level != nil ? syllables.filter { $0.level <= level! } : syllables
            return items.map { FlashcardItem.syllable($0) }
        case "words":
            let items = level != nil ? words.filter { $0.level <= level! } : words
            return items.map { FlashcardItem.word($0) }
        default:
            return []
        }
    }

    // MARK: - Level Information

    func getLevelInfo() -> [LevelInfo] {
        return [
            LevelInfo(level: 1, title: "Lettres de base", subtitle: "א à י", moduleType: "letters", itemCount: getLetters(forLevel: 1).count),
            LevelInfo(level: 2, title: "Lettres suivantes", subtitle: "כ à ת", moduleType: "letters", itemCount: getLetters(forLevel: 2).count),
            LevelInfo(level: 3, title: "Lettres finales", subtitle: "Sofit et variantes", moduleType: "letters", itemCount: getLetters(forLevel: 3).count),
            LevelInfo(level: 4, title: "Voyelles principales", subtitle: "Nekudot de base", moduleType: "vowels", itemCount: getVowels(forLevel: 4).count),
            LevelInfo(level: 5, title: "Voyelles avancees", subtitle: "Shva et Hatafim", moduleType: "vowels", itemCount: getVowels(forLevel: 5).count),
            LevelInfo(level: 6, title: "Syllabes simples", subtitle: "Syllabes ouvertes", moduleType: "syllables", itemCount: getSyllables(forLevel: 6).count),
            LevelInfo(level: 7, title: "Syllabes complexes", subtitle: "Syllabes fermees", moduleType: "syllables", itemCount: getSyllables(forLevel: 7).count),
            LevelInfo(level: 8, title: "Mots courants", subtitle: "Vocabulaire de base", moduleType: "words", itemCount: getWords(forLevel: 8).count),
            LevelInfo(level: 9, title: "Mots des prieres", subtitle: "Liturgie", moduleType: "words", itemCount: getWords(forLevel: 9).count),
            LevelInfo(level: 10, title: "Maitrise complete", subtitle: "Revision generale", moduleType: "all", itemCount: 0)
        ]
    }

    // MARK: - Private Loading Methods

    private func loadAllData() {
        letters = loadJSON(filename: "HebrewAlphabet", type: LetterData.self)?.letters ?? []
        vowels = loadJSON(filename: "Vowels", type: VowelData.self)?.vowels ?? []
        syllables = loadJSON(filename: "Syllables", type: SyllableData.self)?.syllables ?? []
        words = loadJSON(filename: "Words", type: WordData.self)?.words ?? []

        print("DataService: Loaded \(letters.count) letters, \(vowels.count) vowels, \(syllables.count) syllables, \(words.count) words")
    }

    private func loadJSON<T: Decodable>(filename: String, type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: filename, withExtension: "json") else {
            print("DataService: Could not find \(filename).json")
            return nil
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("DataService: Error loading \(filename).json: \(error)")
            return nil
        }
    }
}

struct LevelInfo: Identifiable {
    let id = UUID()
    let level: Int
    let title: String
    let subtitle: String
    let moduleType: String
    let itemCount: Int
}
