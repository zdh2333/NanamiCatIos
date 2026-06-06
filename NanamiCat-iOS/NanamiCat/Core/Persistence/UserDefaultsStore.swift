import Foundation

@MainActor
final class UserDefaultsStore: ObservableObject {
    @Published var locale: AppLocale {
        didSet { defaults.set(locale.rawValue, forKey: UserDefaultsKeys.locale) }
    }

    @Published var theme: AppThemeID {
        didSet { defaults.set(theme.rawValue, forKey: UserDefaultsKeys.theme) }
    }

    @Published var mode: PuzzleMode {
        didSet { defaults.set(mode.rawValue, forKey: UserDefaultsKeys.mode) }
    }

    @Published var nickname: String {
        didSet { defaults.set(nickname, forKey: UserDefaultsKeys.nickname) }
    }

    @Published var playerId: String {
        didSet { defaults.set(playerId, forKey: UserDefaultsKeys.playerId) }
    }

    private let defaults = UserDefaults.standard

    init() {
        locale = AppLocale(rawValue: defaults.string(forKey: UserDefaultsKeys.locale) ?? "") ?? .zh
        theme = AppThemeID.resolved(from: defaults.string(forKey: UserDefaultsKeys.theme) ?? "")
        mode = PuzzleMode(rawValue: defaults.string(forKey: UserDefaultsKeys.mode) ?? "") ?? .text
        nickname = defaults.string(forKey: UserDefaultsKeys.nickname) ?? ""
        playerId = defaults.string(forKey: UserDefaultsKeys.playerId) ?? ""
    }
}
