import SwiftUI

struct AppPalette {
    let canvas: Color
    let surface: Color
    let ink: Color
    let muted: Color
    let primary: Color
    let secondary: Color
    let accent: Color
    let accentSoft: Color

    static func palette(for theme: AppThemeID, colorScheme: ColorScheme) -> AppPalette {
        let tokens = MorandiTokens.forTheme(theme)
        if colorScheme == .dark {
            return AppPalette(
                canvas: Color(red: 0.07, green: 0.07, blue: 0.08),
                surface: Color(red: 0.14, green: 0.14, blue: 0.15),
                ink: Color(red: 0.96, green: 0.96, blue: 0.97),
                muted: Color(red: 0.63, green: 0.64, blue: 0.67),
                primary: tokens.primaryDark,
                secondary: tokens.secondaryDark,
                accent: tokens.accentDark,
                accentSoft: tokens.accentDark.opacity(0.22)
            )
        }

        return AppPalette(
            canvas: tokens.canvas,
            surface: tokens.surface,
            ink: Color(red: 0.09, green: 0.09, blue: 0.11),
            muted: Color(red: 0.44, green: 0.45, blue: 0.48),
            primary: tokens.primary,
            secondary: tokens.secondary,
            accent: tokens.accent,
            accentSoft: tokens.accent.opacity(0.12)
        )
    }

    func previewSwatch(for theme: AppThemeID) -> (primary: Color, secondary: Color, accent: Color) {
        let tokens = MorandiTokens.forTheme(theme)
        return (tokens.primary, tokens.secondary, tokens.accent)
    }
}

private struct MorandiTokens {
    let canvas: Color
    let surface: Color
    let primary: Color
    let secondary: Color
    let accent: Color
    let primaryDark: Color
    let secondaryDark: Color
    let accentDark: Color

    static func forTheme(_ theme: AppThemeID) -> MorandiTokens {
        switch theme {
        case .zincMist:
            return MorandiTokens(
                canvas: Color(red: 0.94, green: 0.94, blue: 0.95),
                surface: .white,
                primary: Color(red: 0.42, green: 0.45, blue: 0.50),
                secondary: Color(red: 0.61, green: 0.64, blue: 0.68),
                accent: Color(red: 0.36, green: 0.54, blue: 0.60),
                primaryDark: Color(red: 0.68, green: 0.71, blue: 0.75),
                secondaryDark: Color(red: 0.52, green: 0.55, blue: 0.58),
                accentDark: Color(red: 0.52, green: 0.72, blue: 0.78)
            )
        case .roseDust:
            return MorandiTokens(
                canvas: Color(red: 0.97, green: 0.95, blue: 0.95),
                surface: Color(red: 1.0, green: 0.99, blue: 0.99),
                primary: Color(red: 0.65, green: 0.55, blue: 0.58),
                secondary: Color(red: 0.77, green: 0.67, blue: 0.69),
                accent: Color(red: 0.69, green: 0.54, blue: 0.58),
                primaryDark: Color(red: 0.82, green: 0.72, blue: 0.75),
                secondaryDark: Color(red: 0.68, green: 0.58, blue: 0.61),
                accentDark: Color(red: 0.85, green: 0.68, blue: 0.72)
            )
        case .sageCalm:
            return MorandiTokens(
                canvas: Color(red: 0.95, green: 0.96, blue: 0.94),
                surface: Color(red: 0.98, green: 0.99, blue: 0.98),
                primary: Color(red: 0.54, green: 0.61, blue: 0.55),
                secondary: Color(red: 0.71, green: 0.75, blue: 0.71),
                accent: Color(red: 0.48, green: 0.58, blue: 0.50),
                primaryDark: Color(red: 0.72, green: 0.78, blue: 0.73),
                secondaryDark: Color(red: 0.58, green: 0.64, blue: 0.59),
                accentDark: Color(red: 0.62, green: 0.76, blue: 0.66)
            )
        case .blueHaze:
            return MorandiTokens(
                canvas: Color(red: 0.94, green: 0.95, blue: 0.97),
                surface: Color(red: 0.98, green: 0.98, blue: 0.99),
                primary: Color(red: 0.54, green: 0.61, blue: 0.71),
                secondary: Color(red: 0.66, green: 0.71, blue: 0.78),
                accent: Color(red: 0.48, green: 0.56, blue: 0.66),
                primaryDark: Color(red: 0.72, green: 0.77, blue: 0.85),
                secondaryDark: Color(red: 0.58, green: 0.64, blue: 0.72),
                accentDark: Color(red: 0.58, green: 0.68, blue: 0.82)
            )
        }
    }
}

enum NanamiCatMascotSize {
    case mini, header, gameHeader, empty, celebration

    var dimension: CGFloat {
        switch self {
        case .mini: return 20
        case .header: return 28
        case .gameHeader: return 40
        case .empty: return 36
        case .celebration: return 44
        }
    }
}

struct NanamiCatMascot: View {
    var size: NanamiCatMascotSize = .header
    var accent: Color = Color(red: 0.11, green: 0.11, blue: 0.12)

    var body: some View {
        ZStack {
            Circle()
                .fill(accent)
                .frame(width: size.dimension * 0.88, height: size.dimension * 0.88)
            CatFace(accent: accent)
                .frame(width: size.dimension, height: size.dimension)
        }
        .accessibilityLabel("NanamiCat")
    }
}

private struct CatFace: View {
    let accent: Color

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height
            let ear = Path { p in
                p.move(to: CGPoint(x: w * 0.22, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.12, y: h * 0.08))
                p.addLine(to: CGPoint(x: w * 0.38, y: h * 0.28))
                p.closeSubpath()
            }
            context.fill(ear, with: .color(accent))
            let earR = Path { p in
                p.move(to: CGPoint(x: w * 0.78, y: h * 0.38))
                p.addLine(to: CGPoint(x: w * 0.88, y: h * 0.08))
                p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.28))
                p.closeSubpath()
            }
            context.fill(earR, with: .color(accent))

            let eyeL = CGRect(x: w * 0.30, y: h * 0.42, width: w * 0.10, height: h * 0.14)
            let eyeR = CGRect(x: w * 0.60, y: h * 0.42, width: w * 0.10, height: h * 0.14)
            context.fill(Ellipse().path(in: eyeL), with: .color(.white))
            context.fill(Ellipse().path(in: eyeR), with: .color(.white))
            let pupilL = CGRect(x: w * 0.335, y: h * 0.46, width: w * 0.05, height: h * 0.07)
            let pupilR = CGRect(x: w * 0.615, y: h * 0.46, width: w * 0.05, height: h * 0.07)
            context.fill(Ellipse().path(in: pupilL), with: .color(accent))
            context.fill(Ellipse().path(in: pupilR), with: .color(accent))

            let nose = Path { p in
                p.move(to: CGPoint(x: w * 0.5, y: h * 0.58))
                p.addLine(to: CGPoint(x: w * 0.46, y: h * 0.64))
                p.addLine(to: CGPoint(x: w * 0.54, y: h * 0.64))
                p.closeSubpath()
            }
            context.fill(nose, with: .color(Color(red: 0.85, green: 0.75, blue: 0.78)))
        }
    }
}

struct PawAccent: View {
    var color: Color
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: size * 0.15) {
            ForEach(0..<3, id: \.self) { _ in
                Circle()
                    .fill(color.opacity(0.35))
                    .frame(width: size * 0.35, height: size * 0.35)
            }
        }
        .accessibilityHidden(true)
    }
}

struct PuzzleModeSegment: View {
    @Binding var mode: PuzzleMode
    let locale: AppLocale
    let palette: AppPalette
    let onSelect: (PuzzleMode) -> Void

    var body: some View {
        HStack(spacing: 4) {
            segmentButton(.text, label: L10n.t(.modeText, locale: locale))
            segmentButton(.image, label: L10n.t(.modeImage, locale: locale))
        }
        .padding(4)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(palette.muted.opacity(0.25), lineWidth: 1)
        )
    }

    private func segmentButton(_ value: PuzzleMode, label: String) -> some View {
        Button {
            guard mode != value else { return }
            onSelect(value)
            Haptics.light()
        } label: {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(mode == value ? palette.ink : palette.muted)
                .frame(minWidth: 72, minHeight: 32)
                .background(
                    mode == value ? palette.accentSoft : Color.clear,
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )
                .overlay {
                    if mode == value {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(palette.accent.opacity(0.55), lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(mode == value ? .isSelected : [])
    }
}

struct GameBoardFrame<Content: View>: View {
    let palette: AppPalette
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            content()
            NanamiCatMascot(size: .celebration, accent: palette.ink.opacity(0.08))
                .allowsHitTesting(false)
                .padding(8)
        }
        .padding(12)
        .background(palette.surface.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.muted.opacity(0.18), lineWidth: 1)
        )
    }
}

struct MorandiThemePicker: View {
    @Binding var selection: AppThemeID
    let locale: AppLocale
    let palette: AppPalette

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(AppThemeID.allCases) { theme in
                let swatch = AppPalette.palette(for: theme, colorScheme: .light).previewSwatch(for: theme)
                Button {
                    selection = theme
                    Haptics.light()
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Circle().fill(swatch.primary).frame(width: 18, height: 18)
                            Circle().fill(swatch.secondary).frame(width: 18, height: 18)
                            Circle().fill(swatch.accent).frame(width: 18, height: 18)
                            Spacer()
                            if selection == theme {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(palette.accent)
                            }
                        }
                        Text(theme.displayName(locale: locale))
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(palette.ink)
                        if selection == theme {
                            NanamiCatMascot(size: .mini, accent: Color(red: 0.11, green: 0.11, blue: 0.12))
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        selection == theme ? palette.accentSoft : palette.surface,
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(selection == theme ? palette.accent : palette.muted.opacity(0.25), lineWidth: selection == theme ? 2 : 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

enum DifficultyStyle {
    static func colors(level: Int) -> (background: Color, border: Color) {
        switch level {
        case 1: return (Color(red: 0.99, green: 0.93, blue: 0.70), Color(red: 0.79, green: 0.54, blue: 0.02))
        case 2: return (Color(red: 0.86, green: 0.99, blue: 0.91), Color(red: 0.09, green: 0.64, blue: 0.29))
        case 3: return (Color(red: 0.86, green: 0.93, blue: 0.99), Color(red: 0.15, green: 0.39, blue: 0.92))
        default: return (Color(red: 0.93, green: 0.87, blue: 0.99), Color(red: 0.58, green: 0.20, blue: 0.92))
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    let accent: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .background(accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    let palette: AppPalette

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(palette.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(minHeight: 44)
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(palette.muted.opacity(0.35)))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

extension View {
    func shake(trigger: Bool, reducedMotion: Bool) -> some View {
        modifier(ShakeEffect(trigger: trigger, reducedMotion: reducedMotion))
    }

    func unlockCelebration(tick: Int, palette: AppPalette, reduceMotion: Bool) -> some View {
        modifier(UnlockCelebrationModifier(tick: tick, palette: palette, reduceMotion: reduceMotion))
    }
}

private struct UnlockCelebrationModifier: ViewModifier {
    let tick: Int
    let palette: AppPalette
    let reduceMotion: Bool
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if visible {
                    VStack(spacing: 8) {
                        NanamiCatMascot(size: .celebration)
                        PawAccent(color: palette.accent, size: 16)
                    }
                    .padding(16)
                    .background(palette.surface.opacity(0.95), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: palette.ink.opacity(0.08), radius: 12, y: 4)
                    .transition(reduceMotion ? .opacity : .scale.combined(with: .opacity))
                }
            }
            .onChange(of: tick) { _, newValue in
                guard newValue > 0 else { return }
                withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.4, dampingFraction: 0.75)) {
                    visible = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeOut(duration: 0.25)) { visible = false }
                }
            }
    }
}

private struct ShakeEffect: ViewModifier {
    let trigger: Bool
    let reducedMotion: Bool
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: offset)
            .onChange(of: trigger) { _, newValue in
                guard newValue, !reducedMotion else { return }
                withAnimation(.default) {
                    offset = -4
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { offset = 4 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { offset = -3 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) { offset = 0 }
            }
    }
}

enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
