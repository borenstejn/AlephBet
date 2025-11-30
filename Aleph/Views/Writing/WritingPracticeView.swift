import SwiftUI
import PencilKit

/// Vue pour la pratique de l'ecriture des lettres hebraiques
/// Note: Cette fonctionnalite est prevue pour une version post-MVP
struct WritingPracticeView: View {
    let letter: Letter?

    @State private var canvasView = PKCanvasView()
    @State private var showGuide = true

    var body: some View {
        VStack(spacing: 20) {
            // Header
            if let letter = letter {
                VStack(spacing: 8) {
                    Text(letter.character)
                        .font(.system(size: 120))
                        .foregroundColor(showGuide ? .gray.opacity(0.3) : .clear)

                    Text(letter.name)
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            }

            // Canvas area
            ZStack {
                // Guide layer
                if showGuide, let letter = letter {
                    Text(letter.character)
                        .font(.system(size: 200))
                        .foregroundColor(.gray.opacity(0.15))
                }

                // Drawing canvas
                CanvasRepresentable(canvasView: $canvasView)
                    .frame(height: 300)
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8)
            }

            // Controls
            HStack(spacing: 20) {
                Button {
                    showGuide.toggle()
                } label: {
                    Label(
                        showGuide ? "Masquer le guide" : "Afficher le guide",
                        systemImage: showGuide ? "eye.slash" : "eye"
                    )
                }

                Button {
                    canvasView.drawing = PKDrawing()
                } label: {
                    Label("Effacer", systemImage: "trash")
                }
                .foregroundColor(.red)
            }

            Spacer()

            // Info
            Text("Tracez la lettre avec votre doigt ou Apple Pencil")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .navigationTitle("Tracage")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Canvas Representable

struct CanvasRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 10)
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.drawingPolicy = .anyInput
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

#Preview {
    NavigationStack {
        WritingPracticeView(letter: Letter(
            character: "א",
            name: "Aleph",
            nameHebrew: "אלף",
            phonetic: "'",
            audioFileName: "letter_aleph.m4a",
            level: 1
        ))
    }
}
