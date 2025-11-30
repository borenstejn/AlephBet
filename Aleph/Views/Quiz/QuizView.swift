import SwiftUI

struct QuizView: View {
    let moduleType: String
    var level: Int? = nil
    var questionCount: Int = 10

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = QuizViewModel()

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if viewModel.isQuizComplete {
                QuizResultView(viewModel: viewModel) {
                    dismiss()
                }
            } else if let question = viewModel.currentQuestion {
                VStack(spacing: 20) {
                    // Progress
                    quizProgress

                    // Question
                    QuestionView(
                        question: question,
                        selectedAnswer: viewModel.selectedAnswer,
                        isRevealed: viewModel.isAnswerRevealed,
                        onSelectAnswer: { answer in
                            viewModel.selectAnswer(answer)
                        },
                        onPlayAudio: {
                            viewModel.playCurrentQuestionAudio()
                        }
                    )

                    Spacer()

                    // Action button
                    actionButton
                }
                .padding()
            } else {
                loadingView
            }
        }
        .navigationTitle("Quiz")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(.secondary)
                }
            }
        }
        .onAppear {
            viewModel.startQuiz(
                moduleType: moduleType,
                level: level,
                questionCount: questionCount
            )
        }
    }

    // MARK: - Progress

    private var quizProgress: some View {
        VStack(spacing: 8) {
            ProgressView(value: viewModel.progress)
                .tint(AppColors.primary)

            HStack {
                Text(viewModel.progressText)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                HStack(spacing: 8) {
                    Label("\(viewModel.correctCount)", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.green)

                    Label("\(viewModel.incorrectCount)", systemImage: "xmark.circle.fill")
                        .foregroundColor(.red)
                }
                .font(.caption)
            }
        }
    }

    // MARK: - Action Button

    private var actionButton: some View {
        Group {
            if viewModel.isAnswerRevealed {
                Button {
                    viewModel.nextQuestion()
                } label: {
                    Text(viewModel.currentQuestionIndex < viewModel.questions.count - 1 ? "Suivant" : "Voir les resultats")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .cornerRadius(12)
                }
            } else if viewModel.selectedAnswer != nil {
                Button {
                    viewModel.revealAnswer()
                } label: {
                    Text("Valider")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .cornerRadius(12)
                }
            } else {
                Text("Selectionnez une reponse")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
        }
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Chargement du quiz...")
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        QuizView(moduleType: "letters")
    }
}
