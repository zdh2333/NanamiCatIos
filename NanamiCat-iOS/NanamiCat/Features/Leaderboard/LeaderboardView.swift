import SwiftUI

struct LeaderboardView: View {
    @EnvironmentObject private var store: UserDefaultsStore
    @StateObject private var viewModel = LeaderboardViewModel()
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = AppPalette.palette(for: store.theme, colorScheme: colorScheme)

        List {
            Section {
                Text(L10n.t(.leaderboardLead, locale: store.locale))
                    .font(.footnote)
                    .foregroundStyle(palette.muted)
                TextField(L10n.t(.playerName, locale: store.locale), text: $store.nickname)
                Button(L10n.t(.saveName, locale: store.locale)) {
                    Task { await viewModel.saveNickname(store: store) }
                }
                .buttonStyle(PrimaryButtonStyle(accent: palette.accent))
            }

            if viewModel.entries.isEmpty {
                HStack(spacing: 12) {
                    NanamiCatMascot(size: .empty)
                    Text(L10n.t(.emptyLeaderboard, locale: store.locale))
                        .foregroundStyle(palette.muted)
                }
                .listRowBackground(palette.surface)
            } else {
                Section {
                    ForEach(Array(viewModel.entries.enumerated()), id: \.element.id) { index, entry in
                        HStack {
                            Text("\(index + 1)")
                                .font(.caption.monospacedDigit())
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(entry.nickname).font(.body.weight(.semibold))
                                Text("\(L10n.t(.textClears, locale: store.locale)) \(entry.textClears) · \(L10n.t(.imageClears, locale: store.locale)) \(entry.imageClears)")
                                    .font(.caption)
                                    .foregroundStyle(palette.muted)
                            }
                            Spacer()
                            Text("\(entry.totalScore)")
                                .font(.headline.monospacedDigit())
                        }
                        .accessibilityElement(children: .combine)
                    }
                } header: {
                    HStack {
                        Text(L10n.t(.playerName, locale: store.locale))
                        Spacer()
                        Text(L10n.t(.totalScore, locale: store.locale))
                    }
                }
            }

            if !viewModel.notice.isEmpty {
                Text(viewModel.notice).font(.footnote)
            }
        }
        .scrollContentBackground(.hidden)
        .background(palette.canvas.ignoresSafeArea())
        .navigationTitle(L10n.t(.leaderboard, locale: store.locale))
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
    }
}
