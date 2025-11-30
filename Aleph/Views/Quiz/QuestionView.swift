import SwiftUI

struct QuestionView: View {
    let question: QuizQuestion
    let selectedAnswer: String?
    let isRevealed: Bool
    let onSelectAnswer: (String) -> Void
    let onPlayAudio: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Question text
            Text(question.questionText)
                .font(.headline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            // Display content (Hebrew or phonetic)
            VStack(spacing: 12) {
                Text(question.displayText)
                    .font(.system(size: isHebrew ? 72 : 36, weight: .medium))
                    .environment(\.layoutDirection, isHebrew ? .rightToLeft : .leftToRight)

                // Audio button
                Button(action: onPlayAudio) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .foregroundColor(AppColors.accent)
                        .padding(12)
                        .background(AppColors.accent.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.systemBackground))
            .cornerRadius(16)

            // Answer options
            VStack(spacing: 12) {
                ForEach(question.options, id: \.self) { option in
                    AnswerButton(
                        text: option,
                        isSelected: selectedAnswer == option,
                        isCorrect: isRevealed ? option == question.correctAnswer : nil,
                        isUserAnswer: isRevealed && selectedAnswer == option,
                        isHebrew: !isHebrew // Options are opposite of display
                    ) {
                        if !isRevealed {
                            onSelectAnswer(option)
                        }
                    }
                }
            }

            // Feedback
            if isRevealed {
                feedbackView
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .animation(.spring(response: 0.3), value: isRevealed)
    }

    private var isHebrew: Bool {
        // Determine if display text is Hebrew by checking for Hebrew characters
        question.displayText.contains { char in
            let scalar = char.unicodeScalars.first!
            return scalar.value >= 0x0590 && scalar.value <= 0x05FF
        }
    }

    private var feedbackView: some View {
        HStack {
            Image(systemName: question.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(question.isCorrect ? .green : .red)

            Text(question.isCorrect ? "Correct !" : "Incorrect")
                .font(.headline)
                .foregroundColor(question.isCorrect ? .green : .red)

            if !question.isCorrect {
                Text("- La reponse etait : \(question.correctAnswer)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(question.isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
        )
    }
}

// MARK: - Answer Button

struct AnswerButton: View {
    let text: String
    let isSelected: Bool
    let isCorrect: Bool?
    let isUserAnswer: Bool
    let isHebrew: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(isHebrew ? .system(size: 28) : .body)
                    .environment(\.layoutDirection, isHebrew ? .rightToLeft : .leftToRight)

                Spacer()

                if let correct = isCorrect {
                    Image(systemName: correct ? "checkmark.circle.fill" : (isUserAnswer ? "xmark.circle.fill" : ""))
                        .foregroundColor(correct ? .green : .red)
                } else if isSelected {
                    Image(systemName: "circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.caption)
                }
            }
            .padding()
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: isSelected ? 2 : 1)
            )
        }
        .disabled(isCorrect != nil)
    }

    private var backgroundColor: Color {
        if let correct = isCorrect {
            if correct {
                return Color.green.opacity(0.1)
            } else if isUserAnswer {
                return Color.red.opacity(0.1)
            }
        }
        if isSelected {
            return AppColors.primary.opacity(0.1)
        }
        return Color(.systemBackground)
    }

    private var foregroundColor: Color {
        if let correct = isCorrect {
            if correct {
                return .green
            } else if isUserAnswer {
                return .red
            }
        }
        return .primary
    }

    private var borderColor: Color {
        if let correct = isCorrect {
            if correct {
                return .green
            } else if isUserAnswer {
                return .red
            }
            return Color.clear
        }
        if isSelected {
            return AppColors.primary
        }
        return Color.gray.opacity(0.3)
    }
}

#Preview {
    QuestionView(
        question: QuizQuestion(
            item: .letter(Letter(
                character: "א",
                name: "Aleph",
                nameHebrew: "אלף",
                phonetic: "'",
                audioFileName: "letter_aleph.m4a",
                level: 1
            )),
            type: .identification,
            questionText: "Comment se prononce cette lettre ?",
            displayText: "א",
            correctAnswer: "'",
            options: ["'", "b", "g", "d"]
        ),
        selectedAnswer: nil,
        isRevealed: false,
        onSelectAnswer: { _ in },
        onPlayAudio: {}
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
