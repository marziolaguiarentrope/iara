import SwiftUI
import SwiftData

struct MainTabView: View {

    @EnvironmentObject var appViewModel: AppViewModel
    @Query private var logs: [DailyLog]
    @Query private var profiles: [UserProfile]

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        TabView(selection: $appViewModel.selectedTab) {
            HomeView()
                .tabItem {
                    Label(AppTab.home.title, systemImage: appViewModel.selectedTab == .home ? AppTab.home.selectedIcon : AppTab.home.icon)
                }
                .tag(AppTab.home)

            AnalysisView()
                .tabItem {
                    Label(AppTab.analysis.title, systemImage: appViewModel.selectedTab == .analysis ? AppTab.analysis.selectedIcon : AppTab.analysis.icon)
                }
                .tag(AppTab.analysis)

            JourneyView()
                .tabItem {
                    Label(AppTab.journey.title, systemImage: appViewModel.selectedTab == .journey ? AppTab.journey.selectedIcon : AppTab.journey.icon)
                }
                .tag(AppTab.journey)

            LearnView()
                .tabItem {
                    Label(AppTab.learn.title, systemImage: appViewModel.selectedTab == .learn ? AppTab.learn.selectedIcon : AppTab.learn.icon)
                }
                .tag(AppTab.learn)

            DiaryView()
                .tabItem {
                    Label(AppTab.diary.title, systemImage: appViewModel.selectedTab == .diary ? AppTab.diary.selectedIcon : AppTab.diary.icon)
                }
                .tag(AppTab.diary)
        }
        .tint(Color(red: 0.91, green: 0.33, blue: 0.48))
        .sheet(isPresented: $appViewModel.showDailyLog) {
            DailyLogView(date: Date())
        }
        .sheet(isPresented: $appViewModel.showPaywall) {
            PaywallView()
        }
        .onAppear {
            if let profile {
                appViewModel.refreshPrediction(logs: logs, profile: profile)
            }
        }
    }
}
