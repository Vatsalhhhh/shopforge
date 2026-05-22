import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Tasks", systemImage: selectedTab == 0 ? "checkmark.circle.fill" : "checkmark.circle")
                }
                .tag(0)

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: selectedTab == 1 ? "chart.bar.fill" : "chart.bar")
                }
                .tag(1)
        }
        .tint(AppTheme.accentLight)
        .onAppear { styleTabBar() }
    }

    private func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppTheme.surface)
        appearance.stackedLayoutAppearance.normal.iconColor   = UIColor(AppTheme.textTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes   = [.foregroundColor: UIColor(AppTheme.textTertiary)]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppTheme.accentLight)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.accentLight)]
        UITabBar.appearance().standardAppearance    = appearance
        UITabBar.appearance().scrollEdgeAppearance  = appearance
    }
}
