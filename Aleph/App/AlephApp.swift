import SwiftUI
import SwiftData

@main
struct AlephApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: UserProgress.self, LevelProgress.self, UserSettings.self)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.layoutDirection, .leftToRight)
        }
        .modelContainer(modelContainer)
    }
}
