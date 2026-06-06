import SwiftUI

struct ContributeView: View {
    @EnvironmentObject private var store: UserDefaultsStore
    @StateObject private var viewModel = ContributeViewModel()
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = AppPalette.palette(for: store.theme, colorScheme: colorScheme)

        Form {
            Section {
                HStack(spacing: 10) {
                    NanamiCatMascot(size: .mini)
                    Text(L10n.t(.contributeLead, locale: store.locale))
                        .font(.footnote)
                        .foregroundStyle(palette.muted)
                }
                TextField(L10n.t(.puzzleTitle, locale: store.locale), text: $viewModel.title)
            }

            ForEach(0..<4, id: \.self) { index in
                Section("\(L10n.t(.groupName, locale: store.locale)) \(index + 1)") {
                    TextField(L10n.t(.groupName, locale: store.locale), text: $viewModel.groups[index].name)
                    TextField(L10n.t(.wordsPlaceholder, locale: store.locale), text: $viewModel.groups[index].words, axis: .vertical)
                        .lineLimit(2...4)
                }
            }

            Section {
                Button(L10n.t(.savePuzzle, locale: store.locale)) {
                    Task { await viewModel.submit(store: store) }
                }
                .buttonStyle(PrimaryButtonStyle(accent: palette.accent))
            }

            if !viewModel.notice.isEmpty {
                Section { Text(viewModel.notice).font(.footnote) }
            }
        }
        .scrollContentBackground(.hidden)
        .background(palette.canvas.ignoresSafeArea())
        .navigationTitle(L10n.t(.contribute, locale: store.locale))
    }
}
