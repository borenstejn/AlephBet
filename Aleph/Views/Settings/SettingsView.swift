import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SettingsViewModel()

    @State private var showingResetAlert = false

    var body: some View {
        Form {
            // Direction section
            directionSection

            // Session section
            sessionSection

            // Audio section
            audioSection

            // Quiz section
            quizSection

            // Appearance section
            appearanceSection

            // Advanced section
            advancedSection

            // About section
            aboutSection
        }
        .navigationTitle("Parametres")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Fermer") {
                    dismiss()
                }
            }
        }
        .alert("Reinitialiser la progression", isPresented: $showingResetAlert) {
            Button("Annuler", role: .cancel) {}
            Button("Reinitialiser", role: .destructive) {
                viewModel.resetProgress()
            }
        } message: {
            Text("Cette action effacera toute votre progression. Cette action est irreversible.")
        }
    }

    // MARK: - Direction Section

    private var directionSection: some View {
        Section {
            Picker("Direction par defaut", selection: $viewModel.defaultDirection) {
                ForEach(FlashcardDirection.allCases, id: \.self) { direction in
                    Label(direction.rawValue, systemImage: direction.icon)
                        .tag(direction)
                }
            }
        } header: {
            Text("Direction")
        } footer: {
            Text("Choisissez dans quel sens presenter les flashcards par defaut.")
        }
    }

    // MARK: - Session Section

    private var sessionSection: some View {
        Section {
            Picker("Cartes par session", selection: $viewModel.cardsPerSession) {
                ForEach(viewModel.cardsPerSessionOptions, id: \.self) { value in
                    Text(viewModel.cardsPerSessionLabel(value)).tag(value)
                }
            }

            Picker("Questions par quiz", selection: $viewModel.questionsPerQuiz) {
                ForEach(viewModel.questionsPerQuizOptions, id: \.self) { value in
                    Text("\(value)").tag(value)
                }
            }
        } header: {
            Text("Session")
        }
    }

    // MARK: - Audio Section

    private var audioSection: some View {
        Section {
            Toggle("Audio automatique", isOn: $viewModel.autoPlayAudio)

            Picker("Vitesse audio", selection: $viewModel.audioSpeed) {
                ForEach(AudioService.AudioSpeed.allCases, id: \.self) { speed in
                    Text(speed.displayName).tag(speed)
                }
            }

            Toggle("Effets sonores", isOn: $viewModel.soundEffectsEnabled)
        } header: {
            Text("Audio")
        }
    }

    // MARK: - Quiz Section

    private var quizSection: some View {
        Section {
            Picker("Timer", selection: $viewModel.quizTimer) {
                ForEach(viewModel.quizTimerOptions, id: \.self) { value in
                    Text(viewModel.quizTimerLabel(value)).tag(value)
                }
            }
        } header: {
            Text("Quiz")
        } footer: {
            Text("Definissez un temps limite par question ou desactivez le timer.")
        }
    }

    // MARK: - Appearance Section

    private var appearanceSection: some View {
        Section {
            Picker("Apparence", selection: $viewModel.darkModePreference) {
                ForEach(DarkModePreference.allCases, id: \.self) { preference in
                    Label(preference.displayName, systemImage: preference.icon)
                        .tag(preference)
                }
            }
        } header: {
            Text("Apparence")
        }
    }

    // MARK: - Advanced Section

    private var advancedSection: some View {
        Section {
            Toggle("Mode enseignant", isOn: $viewModel.teacherModeEnabled)

            Button(role: .destructive) {
                showingResetAlert = true
            } label: {
                Label("Reinitialiser la progression", systemImage: "trash")
                    .foregroundColor(.red)
            }
        } header: {
            Text("Avance")
        } footer: {
            Text("Le mode enseignant debloque tout le contenu sans progression.")
        }
    }

    // MARK: - About Section

    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }

            Link(destination: URL(string: "https://example.com/privacy")!) {
                HStack {
                    Text("Politique de confidentialite")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .foregroundColor(.primary)

            Link(destination: URL(string: "https://example.com/terms")!) {
                HStack {
                    Text("Conditions d'utilisation")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .foregroundColor(.primary)
        } header: {
            Text("A propos")
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
