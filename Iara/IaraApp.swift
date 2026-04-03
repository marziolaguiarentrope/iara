import SwiftUI
import SwiftData

@main
struct IaraApp: App {

    @StateObject private var appViewModel = AppViewModel()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            DailyLog.self,
            DiaryEntry.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Não foi possível inicializar o banco de dados: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if appViewModel.hasCompletedOnboarding {
                    MainTabView()
                        .environmentObject(appViewModel)
                } else {
                    OnboardingView()
                        .environmentObject(appViewModel)
                }
            }
            .modelContainer(sharedModelContainer)
        }
    }
}
