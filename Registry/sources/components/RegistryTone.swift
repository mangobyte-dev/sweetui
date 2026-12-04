import SwiftUI
import SweetUIFoundations

/// The meaning that a colour carries: a status, an emphasis, or none.
///
/// A badge, a card and a list group take a tone, so one word gives one colour on every item.
/// A tone is never the only sign of a meaning: put a symbol or a word with the colour, for a
/// reader who does not see the difference between two hues.
public enum RegistryTone: Sendable, CaseIterable {
    /// No meaning: the primary colour on the surface of the theme.
    case neutral
    /// Less weight than ``neutral``: the secondary colour on the surface of the theme.
    case secondary
    /// The accent of the theme, the tint of the subtree.
    case accent
    /// Success and completion: ``RegistryTheme/positive``.
    case positive
    /// An error or a destructive result: ``RegistryTheme/negative``.
    case negative
    /// Something that needs care: ``RegistryTonePalette/warning``.
    case warning
    /// A notice with no judgement: ``RegistryTonePalette/info``.
    case info
}

/// The two tone colours that ``RegistryTheme`` does not carry. Set them once beside the theme
/// with ``SwiftUI/View/registryTonePalette(_:)``.
public struct RegistryTonePalette: Sendable {
    public var warning: Color
    public var info: Color

    public init(warning: Color = .orange, info: Color = .blue) {
        self.warning = warning
        self.info = info
    }
}

/// The styles of one tone, resolved against a theme and a palette.
public struct RegistryToneStyle {
    /// Text and symbols on ``softFill`` or on the plain surface.
    public let content: AnyShapeStyle
    /// The fill of a soft badge and of a toned band.
    public let softFill: AnyShapeStyle
    /// The outline of a toned container.
    public let stroke: AnyShapeStyle
    /// The fill of a solid badge.
    public let solidFill: AnyShapeStyle
    /// Text and symbols on ``solidFill``.
    public let onSolid: AnyShapeStyle
}

public extension RegistryTone {
    /// The styles of this tone for a theme and a palette.
    ///
    /// The content colour of a hue is the hue mixed with the primary colour, so text on the
    /// soft fill keeps its contrast in light and in dark appearance.
    func style(theme: RegistryTheme, palette: RegistryTonePalette) -> RegistryToneStyle {
        switch self {
        case .neutral:
            RegistryToneStyle(
                content: AnyShapeStyle(.primary),
                softFill: AnyShapeStyle(theme.surface),
                stroke: AnyShapeStyle(theme.border),
                solidFill: AnyShapeStyle(.primary),
                onSolid: AnyShapeStyle(.background)
            )
        case .secondary:
            RegistryToneStyle(
                // A theme that sets both text colours gives the secondary level its own colour
                // at the root, and the content keeps that colour. With no such colour the
                // secondary level of the system is too light on the soft fill, so the content
                // is the primary level at 60 %.
                content: theme.foreground != nil && theme.secondaryForeground != nil
                    ? AnyShapeStyle(.secondary)
                    : AnyShapeStyle(HierarchicalShapeStyle.primary.opacity(0.6)),
                softFill: AnyShapeStyle(theme.surface),
                stroke: AnyShapeStyle(theme.border),
                solidFill: AnyShapeStyle(.secondary),
                onSolid: AnyShapeStyle(.background)
            )
        case .accent:
            RegistryToneStyle(
                // An accent that the theme declares mixes like a hue. An inherited tint is a
                // style, not a colour, so it stays as it is.
                content: theme.accent.map { AnyShapeStyle($0.mix(with: .primary, by: 0.35)) } ?? AnyShapeStyle(TintShapeStyle()),
                softFill: AnyShapeStyle(TintShapeStyle().opacity(0.14)),
                stroke: AnyShapeStyle(TintShapeStyle().opacity(0.45)),
                solidFill: AnyShapeStyle(TintShapeStyle()),
                onSolid: AnyShapeStyle(theme.onAccent)
            )
        case .positive:
            Self.hue(theme.positive, onSolid: .white)
        case .negative:
            Self.hue(theme.negative, onSolid: .white)
        case .warning:
            // A warning hue is light: black text keeps its contrast on the solid fill.
            Self.hue(palette.warning, onSolid: .black)
        case .info:
            Self.hue(palette.info, onSolid: .white)
        }
    }

    private static func hue(_ color: Color, onSolid: Color) -> RegistryToneStyle {
        RegistryToneStyle(
            content: AnyShapeStyle(color.mix(with: .primary, by: 0.35)),
            softFill: AnyShapeStyle(color.opacity(0.16)),
            stroke: AnyShapeStyle(color.opacity(0.5)),
            solidFill: AnyShapeStyle(color),
            onSolid: AnyShapeStyle(onSolid)
        )
    }
}

public extension EnvironmentValues {
    @Entry var registryTonePalette = RegistryTonePalette()
}

public extension View {
    /// Gives the text and the symbols of the receiver the colour of a tone.
    func registryForeground(_ tone: RegistryTone) -> some View {
        modifier(RegistryToneForegroundModifier(tone: tone))
    }

    /// Sets the warning and the info colour of the tones below the receiver. Apply once at the
    /// root, beside the theme.
    func registryTonePalette(_ palette: RegistryTonePalette) -> some View {
        environment(\.registryTonePalette, palette)
    }
}

private struct RegistryToneForegroundModifier: ViewModifier {
    @Environment(\.registryTheme) private var theme
    @Environment(\.registryTonePalette) private var palette

    let tone: RegistryTone

    func body(content: Content) -> some View {
        content
            .foregroundStyle(tone.style(theme: theme, palette: palette).content)
            .registryItem("tone")
    }
}

private struct RegistryTonePreview: View {
    private let tones: [(RegistryTone, String, String)] = [
        (.neutral, "Neutral", "circle"),
        (.secondary, "Secondary", "circle.dotted"),
        (.accent, "Accent", "star"),
        (.positive, "Positive", "checkmark.seal"),
        (.negative, "Negative", "xmark.octagon"),
        (.warning, "Warning", "exclamationmark.triangle"),
        (.info, "Info", "info.circle"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(tones, id: \.1) { tone, name, symbol in
                Label(name, systemImage: symbol)
                    .registryForeground(tone)
            }
        }
        .padding()
    }
}

#Preview("Tone") {
    RegistryTonePreview()
        .tint(.indigo)
}

#Preview("Tone Dark") {
    RegistryTonePreview()
        .tint(.indigo)
        .preferredColorScheme(.dark)
}

#Preview("Tone Right to Left") {
    Label("صحيح", systemImage: "checkmark.seal")
        .registryForeground(.positive)
        .environment(\.layoutDirection, .rightToLeft)
        .padding()
}

#Preview("Tone Accessibility Size") {
    RegistryTonePreview()
        .tint(.indigo)
        .dynamicTypeSize(.accessibility3)
}
