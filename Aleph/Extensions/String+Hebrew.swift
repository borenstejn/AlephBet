import Foundation

extension String {
    /// Verifie si la chaine contient des caracteres hebreux
    var containsHebrew: Bool {
        return self.unicodeScalars.contains { scalar in
            // Plage Unicode de l'hebreu: U+0590 a U+05FF
            return scalar.value >= 0x0590 && scalar.value <= 0x05FF
        }
    }

    /// Verifie si la chaine est entierement en hebreu
    var isHebrew: Bool {
        guard !isEmpty else { return false }
        return self.unicodeScalars.allSatisfy { scalar in
            // Inclut les espaces et la ponctuation
            let value = scalar.value
            return (value >= 0x0590 && value <= 0x05FF) ||
                   scalar.properties.isWhitespace ||
                   CharacterSet.punctuationCharacters.contains(scalar)
        }
    }

    /// Retourne la chaine avec les voyelles hebraiques (nekudot) retirees
    var withoutNekudot: String {
        return self.unicodeScalars.filter { scalar in
            // Les nekudot sont dans la plage U+0591 a U+05C7
            let value = scalar.value
            return !(value >= 0x0591 && value <= 0x05C7)
        }.map { String($0) }.joined()
    }

    /// Decompose une chaine hebraique en ses composants (lettres et voyelles)
    var hebrewComponents: [String] {
        var components: [String] = []
        var currentLetter = ""

        for scalar in self.unicodeScalars {
            let value = scalar.value

            if value >= 0x05D0 && value <= 0x05EA {
                // C'est une lettre hebraique de base
                if !currentLetter.isEmpty {
                    components.append(currentLetter)
                }
                currentLetter = String(scalar)
            } else if value >= 0x0591 && value <= 0x05C7 {
                // C'est une voyelle ou un signe diacritique
                currentLetter.append(String(scalar))
            } else if value >= 0x05D0 && value <= 0x05FF {
                // Autres caracteres hebreux
                currentLetter.append(String(scalar))
            }
        }

        if !currentLetter.isEmpty {
            components.append(currentLetter)
        }

        return components
    }

    /// Compte le nombre de lettres hebraiques (sans compter les voyelles)
    var hebrewLetterCount: Int {
        return self.unicodeScalars.filter { scalar in
            let value = scalar.value
            return value >= 0x05D0 && value <= 0x05EA
        }.count
    }
}

// MARK: - Transliteration

extension String {
    /// Table de transliteration hebreu vers phonetique
    private static let transliterationMap: [Character: String] = [
        "א": "'",
        "ב": "v",
        "ג": "g",
        "ד": "d",
        "ה": "h",
        "ו": "v",
        "ז": "z",
        "ח": "kh",
        "ט": "t",
        "י": "y",
        "כ": "kh",
        "ך": "kh",
        "ל": "l",
        "מ": "m",
        "ם": "m",
        "נ": "n",
        "ן": "n",
        "ס": "s",
        "ע": "'",
        "פ": "f",
        "ף": "f",
        "צ": "ts",
        "ץ": "ts",
        "ק": "k",
        "ר": "r",
        "ש": "sh",
        "ת": "t"
    ]

    /// Tente une transliteration basique de l'hebreu
    var basicTransliteration: String {
        var result = ""

        for char in self {
            if let transliterated = String.transliterationMap[char] {
                result += transliterated
            }
        }

        return result
    }
}
