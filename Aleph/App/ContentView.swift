import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        NavigationStack {
            HomeView()
        }
        .environmentObject(appState)
        .preferredColorScheme(appState.colorScheme)
    }
}

@MainActor
class AppState: ObservableObject {
    @Published var colorScheme: ColorScheme? = nil
    @Published var selectedModule: ModuleType? = nil

    enum ModuleType: String, CaseIterable, Identifiable {
        case letters = "Lettres"
        case vowels = "Voyelles"
        case syllables = "Syllabes"
        case words = "Mots"

        var id: String { rawValue }

        var hebrewName: String {
            switch self {
            case .letters: return "אוֹתִיּוֹת"
            case .vowels: return "נְקֻדּוֹת"
            case .syllables: return "הֲבָרוֹת"
            case .words: return "מִלִּים"
            }
        }

        var icon: String {
            switch self {
            case .letters: return "character"
            case .vowels: return "textformat"
            case .syllables: return "text.word.spacing"
            case .words: return "text.book.closed"
            }
        }

        var description: String {
            switch self {
            case .letters: return "22 lettres + finales"
            case .vowels: return "Nekudot et sons"
            case .syllables: return "Combinaisons"
            case .words: return "Vocabulaire"
            }
        }
    }
}

#Preview {
    ContentView()
}
