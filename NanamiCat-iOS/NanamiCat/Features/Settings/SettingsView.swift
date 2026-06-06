import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: UserDefaultsStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var showRules = false
    @State private var showSponsor = false

    var body: some View {
        let palette = AppPalette.palette(for: store.theme, colorScheme: colorScheme)

        Form {
            Section(L10n.t(.language, locale: store.locale)) {
                Picker(L10n.t(.language, locale: store.locale), selection: $store.locale) {
                    Text("中文").tag(AppLocale.zh)
                    Text("English").tag(AppLocale.en)
                }
            }

            Section {
                MorandiThemePicker(selection: $store.theme, locale: store.locale, palette: palette)
            } header: {
                HStack {
                    Text(L10n.t(.theme, locale: store.locale))
                    Spacer()
                    NanamiCatMascot(size: .mini)
                }
            } footer: {
                Text(L10n.t(.themeFooter, locale: store.locale))
                    .foregroundStyle(palette.muted)
            }

            Section {
                Button(L10n.t(.rulesTitle, locale: store.locale)) { showRules = true }
                Button(L10n.t(.sponsorTitle, locale: store.locale)) { showSponsor = true }
            }

            Section {
                Link("nanamicat.com", destination: URL(string: "https://nanamicat.com")!)
            }
        }
        .scrollContentBackground(.hidden)
        .background(palette.canvas.ignoresSafeArea())
        .navigationTitle(L10n.t(.settings, locale: store.locale))
        .sheet(isPresented: $showRules) {
            NavigationStack {
                ScrollView {
                    Text(L10n.t(.rulesBody, locale: store.locale))
                        .padding()
                }
                .navigationTitle(L10n.t(.rulesTitle, locale: store.locale))
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("OK") { showRules = false } } }
            }
        }
        .sheet(isPresented: $showSponsor) {
            NavigationStack {
                VStack(spacing: 16) {
                    Text(L10n.t(.sponsorBody, locale: store.locale))
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                    if let image = UIImage(named: "wechat-pay") ?? loadSponsorImage() {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 280)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .padding()
                .navigationTitle(L10n.t(.sponsorTitle, locale: store.locale))
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("OK") { showSponsor = false } } }
            }
        }
    }

    private func loadSponsorImage() -> UIImage? {
        guard let url = Bundle.main.url(forResource: "wechat-pay", withExtension: "jpg") else { return nil }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}
