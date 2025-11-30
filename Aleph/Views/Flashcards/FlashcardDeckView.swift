import SwiftUI

struct FlashcardDeckView: View {
    let moduleType: String
    var level: Int? = nil
    var direction: FlashcardDirection = .hebrewToPhonetic

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = FlashcardViewModel()
    @State private var offset: CGFloat = 0
    @State private var showingDirectionPicker = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if viewModel.isSessionComplete {
                sessionCompleteView
            } else if let card = viewModel.currentCard {
                VStack(spacing: 20) {
                    // Progress bar
                    progressBar

                    // Card
                    flashcardContent
                        .offset(x: offset)
                        .gesture(dragGesture)

                    // Controls
                    controlButtons

                    Spacer()
                }
                .padding()
            } else {
                emptyStateView
            }
        }
        .navigationTitle(navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showingDirectionPicker = true
                    } label: {
                        Label("Direction", systemImage: "arrow.left.arrow.right")
                    }

                    Button {
                        viewModel.shuffle()
                    } label: {
                        Label("Melanger", systemImage: "shuffle")
                    }

                    Button {
                        viewModel.resetSession()
                    } label: {
                        Label("Recommencer", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingDirectionPicker) {
            directionPickerSheet
        }
        .onAppear {
            viewModel.setDirection(direction)
            viewModel.loadCards(moduleType: moduleType, level: level)
        }
    }

    private var navigationTitle: String {
        if let level = level {
            return "Niveau \(level)"
        }
        return moduleType.capitalized
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        VStack(spacing: 4) {
            ProgressView(value: viewModel.progress)
                .tint(AppColors.primary)

            HStack {
                Text(viewModel.progressText)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                HStack(spacing: 12) {
                    Label("\(viewModel.knownCount)", systemImage: "checkmark.circle")
                        .foregroundColor(.green)

                    Label("\(viewModel.toReviewCount)", systemImage: "arrow.clockwise.circle")
                        .foregroundColor(.orange)
                }
                .font(.caption)
            }
        }
    }

    // MARK: - Flashcard Content

    private var flashcardContent: some View {
        FlashcardWithInfoView(
            item: viewModel.currentCard!,
            isFlipped: viewModel.isFlipped,
            isFrontHebrew: viewModel.isFrontHebrew,
            onFlip: {
                viewModel.flipCard()
            }
        )
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        HStack(spacing: 40) {
            // To Review button
            Button {
                withAnimation(.spring()) {
                    offset = -300
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    viewModel.markToReview()
                    offset = 0
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 44))
                    Text("A revoir")
                        .font(.caption)
                }
                .foregroundColor(.orange)
            }

            // Audio button
            Button {
                viewModel.playAudio()
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 32))
                    .foregroundColor(AppColors.accent)
            }

            // Known button
            Button {
                withAnimation(.spring()) {
                    offset = 300
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    viewModel.markAsKnown()
                    offset = 0
                }
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                    Text("Je connais")
                        .font(.caption)
                }
                .foregroundColor(.green)
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Drag Gesture

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = value.translation.width
            }
            .onEnded { value in
                let threshold: CGFloat = 100

                withAnimation(.spring()) {
                    if value.translation.width > threshold {
                        offset = 300
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            viewModel.markAsKnown()
                            offset = 0
                        }
                    } else if value.translation.width < -threshold {
                        offset = -300
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            viewModel.markToReview()
                            offset = 0
                        }
                    } else {
                        offset = 0
                    }
                }
            }
    }

    // MARK: - Session Complete View

    private var sessionCompleteView: some View {
        VStack(spacing: 24) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 60))
                .foregroundColor(AppColors.secondary)

            Text("Session terminee !")
                .font(.title.bold())

            VStack(spacing: 12) {
                HStack(spacing: 40) {
                    StatBlock(
                        value: "\(viewModel.knownCount)",
                        label: "Connus",
                        color: .green
                    )

                    StatBlock(
                        value: "\(viewModel.toReviewCount)",
                        label: "A revoir",
                        color: .orange
                    )
                }

                let total = viewModel.knownCount + viewModel.toReviewCount
                if total > 0 {
                    let percentage = Int(Double(viewModel.knownCount) / Double(total) * 100)
                    Text("\(percentage)% de reussite")
                        .font(.headline)
                        .foregroundColor(percentage >= 80 ? .green : .orange)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)

            VStack(spacing: 12) {
                Button {
                    viewModel.resetSession()
                } label: {
                    Label("Recommencer", systemImage: "arrow.counterclockwise")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .cornerRadius(12)
                }

                Button {
                    dismiss()
                } label: {
                    Text("Retour")
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                }
            }
        }
        .padding()
    }

    // MARK: - Empty State View

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "rectangle.on.rectangle.slash")
                .font(.system(size: 50))
                .foregroundColor(.secondary)

            Text("Aucune carte disponible")
                .font(.headline)

            Text("Ce niveau n'a pas encore de contenu.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Direction Picker Sheet

    private var directionPickerSheet: some View {
        NavigationStack {
            List {
                ForEach(FlashcardDirection.allCases, id: \.self) { dir in
                    Button {
                        viewModel.setDirection(dir)
                        showingDirectionPicker = false
                    } label: {
                        HStack {
                            Image(systemName: dir.icon)
                            Text(dir.rawValue)
                            Spacer()
                            if viewModel.direction == dir {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppColors.primary)
                            }
                        }
                    }
                    .foregroundColor(.primary)
                }
            }
            .navigationTitle("Direction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        showingDirectionPicker = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Stat Block

struct StatBlock: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.largeTitle.bold())
                .foregroundColor(color)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        FlashcardDeckView(moduleType: "letters")
    }
}
