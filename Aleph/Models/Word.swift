import Foundation

enum WordCategory: String, Codable, CaseIterable {
    case prayer = "Prière"
    case blessing = "Bénédiction"
    case biblical = "Biblique"
    case common = "Courant"
}

struct Word: Identifiable, Codable, Hashable {
    let id: UUID
    let hebrew: String              // "שָׁלוֹם"
    let phonetic: String            // "shalom"
    let translation: String         // "paix"
    let translationHebrew: String   // Pour le contexte
    let category: WordCategory      // .prayer, .blessing, etc.
    let syllables: [String]         // ["שָׁ", "לוֹם"]
    let audioFileName: String       // "word_shalom.m4a"
    let level: Int                  // Niveau de déblocage (8-9)
    let note: String?               // Note supplémentaire

    enum CodingKeys: String, CodingKey {
        case id, hebrew, phonetic, translation, translationHebrew
        case category, syllables, audioFileName, level, note
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let uuidString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: uuidString) ?? UUID()
        } else {
            self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        }

        self.hebrew = try container.decode(String.self, forKey: .hebrew)
        self.phonetic = try container.decode(String.self, forKey: .phonetic)
        self.translation = try container.decode(String.self, forKey: .translation)
        self.translationHebrew = try container.decodeIfPresent(String.self, forKey: .translationHebrew) ?? ""
        self.category = try container.decode(WordCategory.self, forKey: .category)
        self.syllables = try container.decodeIfPresent([String].self, forKey: .syllables) ?? []
        self.audioFileName = try container.decode(String.self, forKey: .audioFileName)
        self.level = try container.decode(Int.self, forKey: .level)
        self.note = try container.decodeIfPresent(String.self, forKey: .note)
    }

    init(
        id: UUID = UUID(),
        hebrew: String,
        phonetic: String,
        translation: String,
        translationHebrew: String = "",
        category: WordCategory,
        syllables: [String] = [],
        audioFileName: String,
        level: Int,
        note: String? = nil
    ) {
        self.id = id
        self.hebrew = hebrew
        self.phonetic = phonetic
        self.translation = translation
        self.translationHebrew = translationHebrew
        self.category = category
        self.syllables = syllables
        self.audioFileName = audioFileName
        self.level = level
        self.note = note
    }
}

struct WordData: Codable {
    let words: [Word]
}
