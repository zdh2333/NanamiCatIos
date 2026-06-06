import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: UserDefaultsStore
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = AppPalette.palette(for: store.theme, colorScheme: colorScheme)

        TabView {
            NavigationStack {
                GameView(store: store)
            }
            .tabItem { Label(L10n.t(.appName, locale: store.locale), systemImage: "square.grid.3x3") }

            NavigationStack {
                LeaderboardView()
            }
            .tabItem { Label(L10n.t(.leaderboard, locale: store.locale), systemImage: "trophy") }

            NavigationStack {
                ContributeView()
            }
            .tabItem { Label(L10n.t(.contribute, locale: store.locale), systemImage: "square.and.pencil") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label(L10n.t(.settings, locale: store.locale), systemImage: "gearshape") }
        }
        .tint(palette.accent)
    }
}
