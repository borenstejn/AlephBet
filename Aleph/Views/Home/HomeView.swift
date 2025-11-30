import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appState: AppState
    @StateObject private var progressViewModel = ProgressViewModel()

    @State private var showingSettings = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                headerSection

                // Stats rapides
                quickStatsSection

                // Bouton Continuer
                continueButton

                // Modules
                modulesSection

                // Niveaux
                levelsSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Text("Aleph")
                    .font(.title.bold())
                    .foregroundColor(AppColors.primary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .sheet(isPresented: $showingSettings) {
            NavigationStack {
                SettingsView()
            }
        }
        .onAppear {
            ProgressService.shared.configure(with: modelContext)
            progressViewModel.loadData(modelContext: modelContext)
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("א")
                .font(.system(size: 80))
                .foregroundColor(AppColors.primary)

            Text("Bienvenue dans Aleph")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .padding(.top)
    }

    // MARK: - Quick Stats

    private var quickStatsSection: some View {
        HStack(spacing: 16) {
            StatCard(
                icon: "flame.fill",
                value: "\(progressViewModel.overallStats.currentStreak)",
                label: "Jours",
                color: .orange
            )

            StatCard(
                icon: "star.fill",
                value: "\(progressViewModel.totalStars)",
                label: "Etoiles",
                color: .yellow
            )

            StatCard(
                icon: "checkmark.circle.fill",
                value: "\(progressViewModel.overallStats.totalMastered)",
                label: "Maitrise",
                color: .green
            )

            if progressViewModel.itemsToReview > 0 {
                StatCard(
                    icon: "clock.fill",
                    value: "\(progressViewModel.itemsToReview)",
                    label: "A revoir",
                    color: .blue
                )
            }
        }
    }

    // MARK: - Continue Button

    private var continueButton: some View {
        NavigationLink {
            ModuleSelectionView(module: .letters)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Continuer")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("Niveau \(progressViewModel.currentLevel)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            .padding()
            .background(
                LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
    }

    // MARK: - Modules Section

    private var modulesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Modules")
                .font(.title2.bold())
                .padding(.horizontal, 4)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(AppState.ModuleType.allCases) { module in
                    ModuleCard(module: module)
                }
            }
        }
    }

    // MARK: - Levels Section

    private var levelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Progression")
                .font(.title2.bold())
                .padding(.horizontal, 4)

            ForEach(progressViewModel.levelProgresses) { level in
                LevelRow(levelProgress: level)
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)

            Text(value)
                .font(.headline)

            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Module Card

struct ModuleCard: View {
    let module: AppState.ModuleType

    var body: some View {
        NavigationLink {
            ModuleSelectionView(module: module)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: module.icon)
                    .font(.title)
                    .foregroundColor(AppColors.primary)

                Text(module.hebrewName)
                    .font(.title3)
                    .foregroundColor(.primary)

                Text(module.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(module.description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Level Row

struct LevelRow: View {
    let levelProgress: LevelProgressItem

    var body: some View {
        NavigationLink {
            LevelDetailView(level: levelProgress)
        } label: {
            HStack(spacing: 12) {
                // Level number
                ZStack {
                    Circle()
                        .fill(levelProgress.isUnlocked ? AppColors.primary : Color.gray.opacity(0.3))
                        .frame(width: 44, height: 44)

                    if levelProgress.isUnlocked {
                        Text("\(levelProgress.level)")
                            .font(.headline)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.white)
                    }
                }

                // Level info
                VStack(alignment: .leading, spacing: 2) {
                    Text(levelProgress.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(levelProgress.isUnlocked ? .primary : .secondary)

                    Text(levelProgress.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Stars
                if levelProgress.isCompleted {
                    HStack(spacing: 2) {
                        ForEach(0..<3, id: \.self) { index in
                            Image(systemName: levelProgress.starsArray[index] ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .opacity(levelProgress.isUnlocked ? 1 : 0.6)
        }
        .disabled(!levelProgress.isUnlocked)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        HomeView()
    }
    .environmentObject(AppState())
}
