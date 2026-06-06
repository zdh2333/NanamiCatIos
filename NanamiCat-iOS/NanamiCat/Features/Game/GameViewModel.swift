import Foundation
import UIKit

@MainActor
final class GameViewModel: ObservableObject {
    @Published private(set) var puzzle: Puzzle
    @Published private(set) var boardItems: [PuzzleItem] = []
    @Published var selectedIDs: Set<String> = []
    @Published private(set) var solvedGroups: [PuzzleGroup] = []
    @Published var mistakes = 0
    @Published var message = ""
    @Published var notice = ""
    @Published private(set) var isComplete = false
    @Published var hintIndex = 0

    private let store: UserDefaultsStore
    private var textIndex: Int
    private var imageIndex: Int

    var maxMistakes: Int { PuzzleCatalog.shared.maxMistakes }

    init(store: UserDefaultsStore) {
        self.store = store
        textIndex = PuzzleEngine.todayIndex(count: PuzzleCatalog.shared.textPuzzleCount)
        imageIndex = PuzzleEngine.todayIndex(count: PuzzleCatalog.shared.imagePuzzleCount)
        puzzle = store.mode == .image ? PuzzleCatalog.imagePuzzles[imageIndex] : PuzzleCatalog.textPuzzles[textIndex]
        resetBoard()
        message = store.mode == .image ? L10n.t(.imageIntro, locale: store.locale) : L10n.t(.intro, locale: store.locale)
    }

    func reloadForSettingsChange() {
        loadPuzzle(for: store.mode)
    }

    func chooseMode(_ mode: PuzzleMode) {
        guard store.mode != mode else { return }
        store.mode = mode
        loadPuzzle(for: mode)
    }

    private func loadPuzzle(for mode: PuzzleMode) {
        let pool = mode == .image ? PuzzleCatalog.imagePuzzles : PuzzleCatalog.textPuzzles
        let index = mode == .image ? imageIndex : textIndex
        guard pool.indices.contains(index) else { return }
        puzzle = pool[index]
        resetRound()
        message = mode == .image ? L10n.t(.imageIntro, locale: store.locale) : L10n.t(.intro, locale: store.locale)
    }

    func toggleSelection(_ item: PuzzleItem) {
        guard !isComplete, !solvedGroups.contains(where: { $0.items.contains(where: { $0.id == item.id }) }) else { return }
        if selectedIDs.contains(item.id) {
            selectedIDs.remove(item.id)
        } else if selectedIDs.count < 4 {
            selectedIDs.insert(item.id)
            Haptics.light()
        }
    }

    func clearSelection() {
        selectedIDs.removeAll()
        message = store.locale == .zh ? "已取消当前选择。" : "Selection cleared."
    }

    func submitGuess() {
        guard selectedIDs.count == 4 else {
            message = L10n.t(.chooseFour, locale: store.locale)
            return
        }

        let guessKey = selectedIDs.sorted().joined(separator: "|")
        if let matched = puzzle.groups.first(where: { group in
            !solvedGroups.contains(where: { $0.name == group.name }) &&
            Set(group.items.map(\.id)) == selectedIDs
        }) {
            solvedGroups.append(matched)
            selectedIDs.removeAll()
            if solvedGroups.count == puzzle.groups.count {
                isComplete = true
                message = L10n.t(.complete, locale: store.locale)
                Haptics.success()
                Task { await submitScoreIfPossible() }
            } else {
                message = store.locale == .zh ? "答对一组：\(matched.name)" : "Correct group: \(PuzzleLocalization.term(matched.name, locale: store.locale))"
                Haptics.success()
            }
            return
        }

        mistakes += 1
        message = mistakes >= maxMistakes ? L10n.t(.out, locale: store.locale) : nearMissMessage()
        Haptics.warning()
    }

    func useHint() {
        let unsolved = puzzle.groups.filter { group in !solvedGroups.contains(where: { $0.name == group.name }) }
        guard !unsolved.isEmpty else { return }
        let group = unsolved[hintIndex % unsolved.count]
        hintIndex += 1
        let name = PuzzleLocalization.term(group.name, locale: store.locale)
        if store.locale == .zh {
            message = "提示：有一组与「\(name)」有关。\(puzzle.redHerring)"
        } else {
            message = "Hint: one group relates to \"\(name)\". \(puzzle.redHerring)"
        }
    }

    func shuffleBoard() {
        resetRound()
        message = store.locale == .zh ? "已重新打乱并重开本题。" : "Puzzle reset and shuffled."
    }

    func nextPuzzle() {
        if store.mode == .image {
            imageIndex = (imageIndex + 1) % PuzzleCatalog.shared.imagePuzzleCount
            puzzle = PuzzleCatalog.imagePuzzles[imageIndex]
        } else {
            textIndex = (textIndex + 1) % PuzzleCatalog.shared.textPuzzleCount
            puzzle = PuzzleCatalog.textPuzzles[textIndex]
        }
        resetRound()
        message = store.mode == .image ? L10n.t(.imageIntro, locale: store.locale) : L10n.t(.intro, locale: store.locale)
    }

    func shareText() -> String {
        let abstract = PuzzleEngine.mostAbstractGroup(in: puzzle).map { PuzzleLocalization.term($0.name, locale: store.locale) } ?? "-"
        return """
        \(L10n.t(.appName, locale: store.locale)) \(PuzzleLocalization.puzzleLabel(puzzle, locale: store.locale))
        \(solvedGroups.count)/4
        \(L10n.t(.mistakes, locale: store.locale)): \(mistakes)
        \(L10n.t(.abstractTitle, locale: store.locale)): \(abstract)
        https://nanamicat.com
        """
    }

    private func nearMissMessage() -> String {
        let counts = puzzle.groups.map { group -> (String, Int) in
            let count = group.items.filter { selectedIDs.contains($0.id) }.count
            return (PuzzleLocalization.term(group.name, locale: store.locale), count)
        }.sorted { $0.1 > $1.1 }

        if counts.first?.1 == 3, let name = counts.first?.0 {
            return store.locale == .zh
                ? "红鲱鱼出现：你摸到了「\(name)」的边，但有一个项目在误导你。"
                : "Red herring: you are close to \"\(name)\", but one item is pulling you away."
        }
        return L10n.t(.wrong, locale: store.locale)
    }

    private func submitScoreIfPossible() async {
        let trimmed = store.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            notice = L10n.t(.needsName, locale: store.locale)
            return
        }
        do {
            let player = try await APIClient.shared.registerPlayer(nickname: trimmed, playerId: store.playerId.nilIfEmpty)
            store.playerId = player.id
            store.nickname = player.nickname
            try await APIClient.shared.submitScore(
                playerId: player.id,
                nickname: player.nickname,
                mode: puzzle.type,
                puzzleId: puzzle.id
            )
            notice = L10n.t(.savedScore, locale: store.locale)
        } catch {
            notice = error.localizedDescription
        }
    }

    private func resetRound() {
        solvedGroups = []
        selectedIDs = []
        mistakes = 0
        isComplete = false
        hintIndex = 0
        resetBoard()
    }

    private func resetBoard() {
        boardItems = PuzzleEngine.shuffleItems(PuzzleEngine.allItems(in: puzzle))
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}

@MainActor
final class LeaderboardViewModel: ObservableObject {
    @Published var entries: [LeaderboardEntry] = []
    @Published var notice = ""
    @Published var isLoading = false

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            entries = try await APIClient.shared.fetchLeaderboard()
        } catch {
            notice = error.localizedDescription
        }
    }

    func saveNickname(store: UserDefaultsStore) async {
        let trimmed = store.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        do {
            let player = try await APIClient.shared.registerPlayer(nickname: trimmed, playerId: store.playerId.nilIfEmpty)
            store.playerId = player.id
            store.nickname = player.nickname
            notice = store.locale == .zh ? "昵称已保存。" : "Nickname saved."
            await load()
        } catch {
            notice = error.localizedDescription
        }
    }
}

@MainActor
final class ContributeViewModel: ObservableObject {
    @Published var title = ""
    @Published var groups: [DraftGroup] = (0..<4).map { _ in DraftGroup() }
    @Published var notice = ""

    struct DraftGroup {
        var name = ""
        var words = ""
    }

    func submit(store: UserDefaultsStore) async {
        do {
            var playerId: String?
            let trimmed = store.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                let player = try await APIClient.shared.registerPlayer(nickname: trimmed, playerId: store.playerId.nilIfEmpty)
                store.playerId = player.id
                store.nickname = player.nickname
                playerId = player.id
            }
            let payloadGroups = groups.map { group in
                PuzzleSubmissionGroup(
                    name: group.name.trimmingCharacters(in: .whitespacesAndNewlines),
                    words: group.words
                        .split(whereSeparator: { ",，\n".contains($0) })
                        .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty }
                )
            }
            _ = try await APIClient.shared.submitPuzzle(PuzzleSubmissionPayload(
                nickname: trimmed.isEmpty ? "Guest" : trimmed,
                playerId: playerId,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                groups: payloadGroups
            ))
            title = ""
            groups = (0..<4).map { _ in DraftGroup() }
            notice = L10n.t(.pendingSaved, locale: store.locale)
        } catch {
            notice = error.localizedDescription
        }
    }
}
