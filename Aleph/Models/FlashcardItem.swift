import Foundation

/// Protocol unifiant tous les items pouvant être affichés comme flashcard
protocol FlashcardDisplayable: Identifiable, Hashable {
    var id: UUID { get }
    var hebrewText: String { get }
    var phoneticText: String { get }
    var audioFileName: String { get }
    var level: Int { get }
}

extension Letter: FlashcardDisplayable {
    var hebrewText: String { character }
    var phoneticText: String { phonetic }
}

extension Vowel: FlashcardDisplayable {
    var hebrewText: String { exampleCombined }
    var phoneticText: String { phonetic }
}

extension Syllable: FlashcardDisplayable {
    var hebrewText: String { characters }
    var phoneticText: String { phonetic }
}

extension Word: FlashcardDisplayable {
    var hebrewText: String { hebrew }
    var phoneticText: String { phonetic }
}

/// Enum wrapper pour gérer tous les types de flashcards
enum FlashcardItem: Identifiable, Hashable {
    case letter(Letter)
    case vowel(Vowel)
    case syllable(Syllable)
    case word(Word)

    var id: UUID {
        switch self {
        case .letter(let l): return l.id
        case .vowel(let v): return v.id
        case .syllable(let s): return s.id
        case .word(let w): return w.id
        }
    }

    var hebrewText: String {
        switch self {
        case .letter(let l): return l.hebrewText
        case .vowel(let v): return v.hebrewText
        case .syllable(let s): return s.hebrewText
        case .word(let w): return w.hebrewText
        }
    }

    var phoneticText: String {
        switch self {
        case .letter(let l): return l.phoneticText
        case .vowel(let v): return v.phoneticText
        case .syllable(let s): return s.phoneticText
        case .word(let w): return w.phoneticText
        }
    }

    var audioFileName: String {
        switch self {
        case .letter(let l): return l.audioFileName
        case .vowel(let v): return v.audioFileName
        case .syllable(let s): return s.audioFileName
        case .word(let w): return w.audioFileName
        }
    }

    var level: Int {
        switch self {
        case .letter(let l): return l.level
        case .vowel(let v): return v.level
        case .syllable(let s): return s.level
        case .word(let w): return w.level
        }
    }

    var itemType: ItemType {
        switch self {
        case .letter: return .letter
        case .vowel: return .vowel
        case .syllable: return .syllable
        case .word: return .word
        }
    }

    var name: String {
        switch self {
        case .letter(let l): return l.name
        case .vowel(let v): return v.name
        case .syllable(let s): return s.phonetic
        case .word(let w): return w.translation
        }
    }

    var details: String {
        switch self {
        case .letter(let l):
            var result = l.phoneticDescription
            if let hint = l.mnemonicHint {
                result += " - \(hint)"
            }
            return result
        case .vowel(let v):
            return "\(v.name) (\(v.type.rawValue))"
        case .syllable(let s):
            return "Type: \(s.type.rawValue)"
        case .word(let w):
            return w.translation
        }
    }
}
