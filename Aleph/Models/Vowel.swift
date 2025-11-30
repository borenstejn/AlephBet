import Foundation

enum VowelType: String, Codable {
    case long
    case short
    case ultraShort
}

enum VowelPosition: String, Codable {
    case below
    case above
    case inline
}

struct Vowel: Identifiable, Codable, Hashable {
    let id: UUID
    let symbol: String              // "ָ"
    let name: String                // "Kamatz"
    let nameHebrew: String          // "קָמָץ"
    let phonetic: String            // "a"
    let phoneticLong: String        // "ah"
    let type: VowelType             // .long, .short, .ultraShort
    let position: VowelPosition     // .below, .above, .inline
    let exampleLetter: String       // "ב"
    let exampleCombined: String     // "בָּ"
    let exampleWord: String         // "בָּרוּךְ"
    let audioFileName: String       // "vowel_kamatz.m4a"
    let level: Int                  // Niveau de déblocage (4-5)

    enum CodingKeys: String, CodingKey {
        case id, symbol, name, nameHebrew, phonetic, phoneticLong
        case type, position, exampleLetter, exampleCombined, exampleWord
        case audioFileName, level
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let uuidString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: uuidString) ?? UUID()
        } else {
            self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        }

        self.symbol = try container.decode(String.self, forKey: .symbol)
        self.name = try container.decode(String.self, forKey: .name)
        self.nameHebrew = try container.decode(String.self, forKey: .nameHebrew)
        self.phonetic = try container.decode(String.self, forKey: .phonetic)
        self.phoneticLong = try container.decodeIfPresent(String.self, forKey: .phoneticLong) ?? ""
        self.type = try container.decode(VowelType.self, forKey: .type)
        self.position = try container.decode(VowelPosition.self, forKey: .position)
        self.exampleLetter = try container.decode(String.self, forKey: .exampleLetter)
        self.exampleCombined = try container.decode(String.self, forKey: .exampleCombined)
        self.exampleWord = try container.decodeIfPresent(String.self, forKey: .exampleWord) ?? ""
        self.audioFileName = try container.decode(String.self, forKey: .audioFileName)
        self.level = try container.decode(Int.self, forKey: .level)
    }

    init(
        id: UUID = UUID(),
        symbol: String,
        name: String,
        nameHebrew: String,
        phonetic: String,
        phoneticLong: String = "",
        type: VowelType,
        position: VowelPosition,
        exampleLetter: String,
        exampleCombined: String,
        exampleWord: String = "",
        audioFileName: String,
        level: Int
    ) {
        self.id = id
        self.symbol = symbol
        self.name = name
        self.nameHebrew = nameHebrew
        self.phonetic = phonetic
        self.phoneticLong = phoneticLong
        self.type = type
        self.position = position
        self.exampleLetter = exampleLetter
        self.exampleCombined = exampleCombined
        self.exampleWord = exampleWord
        self.audioFileName = audioFileName
        self.level = level
    }
}

struct VowelData: Codable {
    let vowels: [Vowel]
}
