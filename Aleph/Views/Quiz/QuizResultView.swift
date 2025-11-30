import SwiftUI

struct QuizResultView: View {
    @ObservedObject var viewModel: QuizViewModel
    let onDismiss: () -> Void

    @State private var showMistakes = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Celebration
                celebrationSection

                // Score card
                scoreCard

                // Stats
                statsGrid

                // Mistakes section
                if !viewModel.mistakes.isEmpty {
                    mistakesSection
                }

                // Actions
                actionsSection
            }
            .padding()
        }
    }

    // MARK: - Celebration Section

    private var celebrationSection: some View {
        VStack(spacing: 12) {
            // Stars
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: index < viewModel.stars ? "star.fill" : "star")
                        .font(.system(size: 40))
                        .foregroundColor(.yellow)
                        .scaleEffect(index < viewModel.stars ? 1.2 : 1.0)
                        .animation(
                            .spring(response: 0.3, dampingFraction: 0.6)
                                .delay(Double(index) * 0.2),
                            value: viewModel.stars
                        )
                }
            }

            Text(celebrationMessage)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }

    private var celebrationMessage: String {
        switch viewModel.score {
        case 90...100:
            return "Excellent !"
        case 70..<90:
            return "Tres bien !"
        case 50..<70:
            return "Pas mal !"
        default:
            return "Continue a t'entrainer !"
        }
    }

    // MARK: - Score Card

    private var scoreCard: some View {
        VStack(spacing: 8) {
            Text("\(viewModel.score)%")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(scoreColor)

            Text("\(viewModel.correctCount) / \(viewModel.questions.count) reponses correctes")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }

    private var scoreColor: Color {
        switch viewModel.score {
        case 80...100: return .green
        case 50..<80: return .orange
        default: return .red
        }
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        HStack(spacing: 16) {
            StatBox(
                icon: "checkmark.circle.fill",
                value: "\(viewModel.correctCount)",
                label: "Correct",
                color: .green
            )

            StatBox(
                icon: "xmark.circle.fill",
                value: "\(viewModel.incorrectCount)",
                label: "Incorrect",
                color: .red
            )

            StatBox(
                icon: "clock.fill",
                value: formatTime(viewModel.timeSpent),
                label: "Temps",
                color: .blue
            )
        }
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        if minutes > 0 {
            return "\(minutes)m \(secs)s"
        }
        return "\(secs)s"
    }

    // MARK: - Mistakes Section

    private var mistakesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation {
                    showMistakes.toggle()
                }
            } label: {
                HStack {
                    Text("Erreurs (\(viewModel.mistakes.count))")
                        .font(.headline)

                    Spacer()

                    Image(systemName: showMistakes ? "chevron.up" : "chevron.down")
                }
                .foregroundColor(.primary)
            }

            if showMistakes {
                VStack(spacing: 8) {
                    ForEach(viewModel.mistakes) { mistake in
                        MistakeRow(mistake: mistake)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }

    // MARK: - Actions Section

    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.restartQuiz()
            } label: {
                Label("Recommencer", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.primary)
                    .cornerRadius(12)
            }

            if !viewModel.mistakes.isEmpty {
                Button {
                    // TODO: Review mistakes only
                } label: {
                    Label("Revoir les erreurs", systemImage: "eye")
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary.opacity(0.1))
                        .cornerRadius(12)
                }
            }

            Button {
                onDismiss()
            } label: {
                Text("Terminer")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3.bold())

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Mistake Row

struct MistakeRow: View {
    let mistake: QuizQuestion

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mistake.displayText)
                    .font(.headline)

                HStack {
                    Text("Ta reponse: ")
                        .foregroundColor(.secondary)
                    Text(mistake.selectedAnswer ?? "-")
                        .foregroundColor(.red)
                }
                .font(.caption)

                HStack {
                    Text("Bonne reponse: ")
                        .foregroundColor(.secondary)
                    Text(mistake.correctAnswer)
                        .foregroundColor(.green)
                }
                .font(.caption)
            }

            Spacer()
        }
        .padding()
        .background(Color.red.opacity(0.05))
        .cornerRadius(8)
    }
}

#Preview {
    QuizResultView(viewModel: QuizViewModel()) {}
}
