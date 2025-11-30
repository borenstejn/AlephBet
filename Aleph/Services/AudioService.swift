import Foundation
import AVFoundation

/// Service pour la lecture audio des lettres, voyelles, syllabes et mots
@MainActor
class AudioService: ObservableObject {
    static let shared = AudioService()

    private var audioPlayer: AVAudioPlayer?
    private var speechSynthesizer: AVSpeechSynthesizer?

    @Published var isPlaying = false
    @Published var audioSpeed: AudioSpeed = .normal

    enum AudioSpeed: String, CaseIterable {
        case slow = "slow"
        case normal = "normal"

        var rate: Float {
            switch self {
            case .slow: return 0.4
            case .normal: return 0.5
            }
        }

        var displayName: String {
            switch self {
            case .slow: return "Lente"
            case .normal: return "Normale"
            }
        }
    }

    private init() {
        setupAudioSession()
        speechSynthesizer = AVSpeechSynthesizer()
    }

    // MARK: - Audio Session Setup

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("AudioService: Failed to setup audio session: \(error)")
        }
    }

    // MARK: - Play Audio File

    /// Joue un fichier audio depuis le bundle
    func playAudio(filename: String) {
        // Essayer de trouver le fichier audio
        let extensions = ["m4a", "mp3", "wav"]

        for ext in extensions {
            if let url = Bundle.main.url(forResource: filename.replacingOccurrences(of: ".\(ext)", with: ""), withExtension: ext) {
                playAudio(url: url)
                return
            }
        }

        // Si le fichier n'existe pas, utiliser la synthese vocale comme fallback
        print("AudioService: Audio file not found: \(filename), using speech synthesis")

        // Extraire le texte du nom de fichier pour la synthese
        let text = extractTextFromFilename(filename)
        speakHebrew(text)
    }

    /// Joue un fichier audio depuis une URL
    func playAudio(url: URL) {
        stopAudio()

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("AudioService: Failed to play audio: \(error)")
        }
    }

    /// Arrete la lecture en cours
    func stopAudio() {
        audioPlayer?.stop()
        speechSynthesizer?.stopSpeaking(at: .immediate)
        isPlaying = false
    }

    // MARK: - Text-to-Speech Fallback

    /// Prononce du texte hebreu en utilisant la synthese vocale
    func speakHebrew(_ text: String) {
        stopAudio()

        let utterance = AVSpeechUtterance(string: text)

        // Chercher une voix hebraique
        if let hebrewVoice = AVSpeechSynthesisVoice(language: "he-IL") {
            utterance.voice = hebrewVoice
        } else {
            // Fallback sur une voix par defaut
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        }

        utterance.rate = audioSpeed.rate
        utterance.pitchMultiplier = 1.0

        isPlaying = true
        speechSynthesizer?.speak(utterance)

        // Reset isPlaying quand la lecture est terminee
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.isPlaying = false
        }
    }

    /// Prononce un item de flashcard
    func speak(_ item: FlashcardItem) {
        speakHebrew(item.hebrewText)
    }

    /// Prononce une lettre
    func speak(_ letter: Letter) {
        // D'abord essayer le fichier audio
        playAudio(filename: letter.audioFileName)
    }

    /// Prononce une voyelle
    func speak(_ vowel: Vowel) {
        playAudio(filename: vowel.audioFileName)
    }

    // MARK: - Helpers

    private func extractTextFromFilename(_ filename: String) -> String {
        // Convertit "letter_aleph.m4a" en texte prononçable
        var name = filename
            .replacingOccurrences(of: "letter_", with: "")
            .replacingOccurrences(of: "vowel_", with: "")
            .replacingOccurrences(of: "syllable_", with: "")
            .replacingOccurrences(of: "word_", with: "")
            .replacingOccurrences(of: ".m4a", with: "")
            .replacingOccurrences(of: ".mp3", with: "")
            .replacingOccurrences(of: "_", with: " ")

        return name
    }

    // MARK: - Settings

    func setSpeed(_ speed: AudioSpeed) {
        audioSpeed = speed
    }
}

// MARK: - Sound Effects
extension AudioService {
    enum SoundEffect: String {
        case correct = "correct"
        case incorrect = "incorrect"
        case flip = "flip"
        case levelUp = "levelup"
        case achievement = "achievement"
    }

    /// Joue un effet sonore
    func playSoundEffect(_ effect: SoundEffect) {
        // Pour le MVP, on peut ignorer les effets sonores
        // ou implementer avec des sons systeme
        switch effect {
        case .correct:
            // Son positif
            break
        case .incorrect:
            // Son negatif
            break
        case .flip:
            // Son de retournement de carte
            break
        case .levelUp:
            // Son de montee de niveau
            break
        case .achievement:
            // Son de succes/badge
            break
        }
    }
}
