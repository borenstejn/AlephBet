import Foundation

enum SyllableType: String, Codable {
    case open      // CV (consonne + voyelle)
    case closed    // CVC (consonne + voyelle + consonne)
}

struct Syllable: Identifiable, Codable, Hashable {
    let id: UUID
    let characters: String          // "בָּ"
    let phonetic: String            // "ba"
    let type: SyllableType          // .open ou .closed
    let components: [String]        // ["ב", "ָ"] ou ["ב", "ַ", "ר"]
    let audioFileName: String       // "syllable_ba.m4a"
    let level: Int                  // Niveau de déblocage (6-7)

    enum CodingKeys: String, CodingKey {
        case id, characters, phonetic, type, components, audioFileName, level
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let uuidString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: uuidString) ?? UUID()
        } else {
            self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        }

        self.characters = try container.decode(String.self, forKey: .characters)
        self.phonetic = try container.decode(String.self, forKey: .phonetic)
        self.type = try container.decode(SyllableType.self, forKey: .type)
        self.components = try container.decodeIfPresent([String].self, forKey: .components) ?? []
        self.audioFileName = try container.decode(String.self, forKey: .audioFileName)
        self.level = try container.decode(Int.self, forKey: .level)
    }

    init(
        id: UUID = UUID(),
        characters: String,
        phonetic: String,
        type: SyllableType,
        components: [String] = [],
        audioFileName: String,
        level: Int
    ) {
        self.id = id
        self.characters = characters
        self.phonetic = phonetic
        self.type = type
        self.components = components
        self.audioFileName = audioFileName
        self.level = level
    }
}

struct SyllableData: Codable {
    let syllables: [Syllable]
}
