import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: UserDefaultsStore
    @StateObject private var viewModel: GameViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(store: UserDefaultsStore) {
        _viewModel = StateObject(wrappedValue: GameViewModel(store: store))
    }

    @State private var unlockCelebrationTick = 0

    var body: some View {
        let palette = AppPalette.palette(for: store.theme, colorScheme: colorScheme)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(palette: palette)
                if !viewModel.solvedGroups.isEmpty {
                    solvedSection(palette: palette)
                }
                statusLine(palette: palette)
                board(palette: palette)
                controls(palette: palette)
                if viewModel.isComplete, let abstract = PuzzleEngine.mostAbstractGroup(in: viewModel.puzzle) {
                    completionCard(group: abstract, palette: palette)
                }
            }
            .padding(20)
        }
        .background(palette.canvas.ignoresSafeArea())
        .unlockCelebration(tick: unlockCelebrationTick, palette: palette, reduceMotion: reduceMotion)
        .onChange(of: viewModel.solvedGroups.count) { oldCount, newCount in
            if newCount > oldCount, newCount < viewModel.puzzle.groups.count {
                unlockCelebrationTick += 1
            }
        }
        .onChange(of: store.locale) { _, _ in viewModel.reloadForSettingsChange() }
        .shake(trigger: viewModel.mistakes > 0 && viewModel.message == L10n.t(.wrong, locale: store.locale), reducedMotion: reduceMotion)
    }

    @ViewBuilder
    private func header(palette: AppPalette) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 6) {
                NanamiCatMascot(size: .gameHeader)
                PawAccent(color: palette.accent, size: 12)
            }
            .padding(10)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(palette.muted.opacity(0.2), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.t(.kicker, locale: store.locale))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(palette.muted)
                Text(L10n.t(.appName, locale: store.locale))
                    .font(.title2.bold())
                    .foregroundStyle(palette.ink)
                Text(metaLine)
                    .font(.footnote)
                    .foregroundStyle(palette.muted)
            }

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                NanamiCatMascot(size: .mini)
                Text("\(L10n.t(.mistakes, locale: store.locale)) \(viewModel.mistakes)/\(viewModel.maxMistakes)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(viewModel.mistakes >= viewModel.maxMistakes ? .red : palette.muted)
            }
        }
    }

    private var metaLine: String {
        [
            PuzzleLocalization.puzzleLabel(viewModel.puzzle, locale: store.locale),
            PuzzleLocalization.puzzleTheme(viewModel.puzzle, locale: store.locale),
            difficultyLabel(viewModel.puzzle.difficulty)
        ].joined(separator: " · ")
    }

    private func difficultyLabel(_ level: Int) -> String {
        if store.locale == .zh {
            return ["", "明黄", "青绿", "靛蓝", "紫玄"][min(level, 4)]
        }
        return ["", "Yellow", "Green", "Blue", "Purple"][min(level, 4)]
    }

    @ViewBuilder
    private func solvedSection(palette: AppPalette) -> some View {
        VStack(spacing: 8) {
            ForEach(viewModel.solvedGroups) { group in
                let colors = DifficultyStyle.colors(level: group.level)
                HStack(alignment: .top, spacing: 10) {
                    NanamiCatMascot(size: .mini)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(PuzzleLocalization.term(group.name, locale: store.locale))
                            .font(.subheadline.weight(.semibold))
                        Text(group.items.map { PuzzleLocalization.itemLabel($0, locale: store.locale) }.joined(separator: " · "))
                            .font(.footnote)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(colors.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(colors.border, lineWidth: 1))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.82), value: viewModel.solvedGroups.count)
    }

    @ViewBuilder
    private func statusLine(palette: AppPalette) -> some View {
        HStack(alignment: .top, spacing: 10) {
            NanamiCatMascot(size: .header)
            Text(viewModel.message)
                .font(.subheadline)
                .foregroundStyle(palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(palette.muted.opacity(0.2), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func board(palette: AppPalette) -> some View {
        GameBoardFrame(palette: palette) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(viewModel.boardItems) { item in
                    let solved = viewModel.solvedGroups.contains { $0.items.contains(where: { $0.id == item.id }) }
                    let selected = viewModel.selectedIDs.contains(item.id)
                    Button {
                        viewModel.toggleSelection(item)
                    } label: {
                        tileContent(item: item, selected: selected, solved: solved, palette: palette)
                    }
                    .buttonStyle(.plain)
                    .disabled(solved || viewModel.isComplete)
                    .accessibilityLabel(PuzzleLocalization.itemLabel(item, locale: store.locale))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .frame(maxWidth: 390)
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func tileContent(item: PuzzleItem, selected: Bool, solved: Bool, palette: AppPalette) -> some View {
        Text(PuzzleLocalization.itemLabel(item, locale: store.locale))
            .font(.subheadline.weight(.medium))
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .lineLimit(2)
            .padding(8)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(selected ? palette.accentSoft : palette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selected ? palette.accent : palette.muted.opacity(0.25), lineWidth: selected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(solved ? 0.35 : 1)
            .scaleEffect(selected && !reduceMotion ? 1.03 : 1)
            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.75), value: selected)
    }

    @ViewBuilder
    private func controls(palette: AppPalette) -> some View {
        VStack(spacing: 10) {
            HStack {
                PawAccent(color: palette.accent, size: 16)
                Spacer()
                NanamiCatMascot(size: .empty)
                Spacer()
                PawAccent(color: palette.accent, size: 16)
            }
            .padding(.horizontal, 8)

            if !viewModel.notice.isEmpty {
                Text(viewModel.notice).font(.footnote).foregroundStyle(palette.muted)
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                Button(L10n.t(.submit, locale: store.locale)) { viewModel.submitGuess() }
                    .buttonStyle(PrimaryButtonStyle(accent: palette.accent))
                Button(L10n.t(.hint, locale: store.locale)) { viewModel.useHint() }
                    .buttonStyle(SecondaryButtonStyle(palette: palette))
                Button(L10n.t(.shuffle, locale: store.locale)) { viewModel.shuffleBoard() }
                    .buttonStyle(SecondaryButtonStyle(palette: palette))
                Button(L10n.t(.clear, locale: store.locale)) { viewModel.clearSelection() }
                    .buttonStyle(SecondaryButtonStyle(palette: palette))
                Button(L10n.t(.next, locale: store.locale)) { viewModel.nextPuzzle() }
                    .buttonStyle(SecondaryButtonStyle(palette: palette))
                if viewModel.isComplete {
                    ShareLink(item: viewModel.shareText()) {
                        Text(L10n.t(.share, locale: store.locale))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(SecondaryButtonStyle(palette: palette))
                }
            }
        }
    }

    @ViewBuilder
    private func completionCard(group: PuzzleGroup, palette: AppPalette) -> some View {
        let colors = DifficultyStyle.colors(level: group.level)
        HStack(alignment: .top, spacing: 12) {
            NanamiCatMascot(size: .celebration)
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.t(.abstractTitle, locale: store.locale))
                    .font(.headline)
                Text(PuzzleLocalization.term(group.name, locale: store.locale))
                    .font(.title3.weight(.semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(colors.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(colors.border))
    }
}

