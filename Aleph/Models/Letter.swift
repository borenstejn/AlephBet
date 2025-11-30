import Foundation

struct Letter: Identifiable, Codable, Hashable {
    let id: UUID
    let character: String           // "א"
    let name: String                // "Aleph"
    let nameHebrew: String          // "אָלֶף"
    let phonetic: String            // "'" (silencieuse) ou "a"
    let phoneticDescription: String // Description de la prononciation
    let hasVariant: Bool            // true pour ב, כ, פ, ש
    let variantCharacter: String?   // "בּ"
    let variantPhonetic: String?    // "b"
    let variantName: String?        // "Bet avec dagesh"
    let isFinal: Bool               // true pour ך, ם, ן, ף, ץ
    let regularForm: String?        // "כ" pour "ך"
    let audioFileName: String       // "letter_aleph.m4a"
    let audioFileNameVariant: String? // "letter_bet_dagesh.m4a"
    let level: Int                  // Niveau de déblocage (1-3)
    let mnemonicHint: String?       // Aide mnémotechnique

    enum CodingKeys: String, CodingKey {
        case id, character, name, nameHebrew, phonetic, phoneticDescription
        case hasVariant, variantCharacter, variantPhonetic, variantName
        case isFinal, regularForm, audioFileName, audioFileNameVariant
        case level, mnemonicHint
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // Try to decode id as UUID, or generate one if it's a string
        if let uuidString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: uuidString) ?? UUID()
        } else {
            self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        }

        self.character = try container.decode(String.self, forKey: .character)
        self.name = try container.decode(String.self, forKey: .name)
        self.nameHebrew = try container.decode(String.self, forKey: .nameHebrew)
        self.phonetic = try container.decode(String.self, forKey: .phonetic)
        self.phoneticDescription = try container.decodeIfPresent(String.self, forKey: .phoneticDescription) ?? ""
        self.hasVariant = try container.decodeIfPresent(Bool.self, forKey: .hasVariant) ?? false
        self.variantCharacter = try container.decodeIfPresent(String.self, forKey: .variantCharacter)
        self.variantPhonetic = try container.decodeIfPresent(String.self, forKey: .variantPhonetic)
        self.variantName = try container.decodeIfPresent(String.self, forKey: .variantName)
        self.isFinal = try container.decodeIfPresent(Bool.self, forKey: .isFinal) ?? false
        self.regularForm = try container.decodeIfPresent(String.self, forKey: .regularForm)
        self.audioFileName = try container.decode(String.self, forKey: .audioFileName)
        self.audioFileNameVariant = try container.decodeIfPresent(String.self, forKey: .audioFileNameVariant)
        self.level = try container.decode(Int.self, forKey: .level)
        self.mnemonicHint = try container.decodeIfPresent(String.self, forKey: .mnemonicHint)
    }

    init(
        id: UUID = UUID(),
        character: String,
        name: String,
        nameHebrew: String,
        phonetic: String,
        phoneticDescription: String = "",
        hasVariant: Bool = false,
        variantCharacter: String? = nil,
        variantPhonetic: String? = nil,
        variantName: String? = nil,
        isFinal: Bool = false,
        regularForm: String? = nil,
        audioFileName: String,
        audioFileNameVariant: String? = nil,
        level: Int,
        mnemonicHint: String? = nil
    ) {
        self.id = id
        self.character = character
        self.name = name
        self.nameHebrew = nameHebrew
        self.phonetic = phonetic
        self.phoneticDescription = phoneticDescription
        self.hasVariant = hasVariant
        self.variantCharacter = variantCharacter
        self.variantPhonetic = variantPhonetic
        self.variantName = variantName
        self.isFinal = isFinal
        self.regularForm = regularForm
        self.audioFileName = audioFileName
        self.audioFileNameVariant = audioFileNameVariant
        self.level = level
        self.mnemonicHint = mnemonicHint
    }
}

struct LetterData: Codable {
    let letters: [Letter]
}
