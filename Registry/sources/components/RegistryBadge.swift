import SwiftUI
import SweetUIFoundations

/// How a badge shows its tone.
public enum RegistryBadgeStyle: Sendable {
    /// A soft fill of the tone, with the content in a strong shade of the tone.
    case soft
    /// The tone as the fill, for a count or a state that must stand out.
    case solid
    /// An outline with no fill.
    case outline
}

public extension View {
    /// Makes the receiver a pill badge in a tone. `controlSize` sets the size.
    ///
    /// The tone is not the only sign of the meaning: give the badge a word, and a symbol
    /// (a `Label`) where the word alone does not carry the status.
    func registryBadge(_ tone: RegistryTone = .neutral, style: RegistryBadgeStyle = .soft) -> some View {
        modifier(RegistryBadgeModifier(tone: tone, style: style))
    }
}

private struct RegistryBadgeModifier: ViewModifier {
    @Environment(\.registryTheme) private var theme
    @Environment(\.registryTonePalette) private var palette
    @Environment(\.controlSize) private var controlSize

    let tone: RegistryTone
    let style: RegistryBadgeStyle

    func body(content: Content) -> some View {
        let resolved = tone.style(theme: theme, palette: palette)

        content
            .font(font.weight(.medium))
            // A badge is one line at its own width; it never wraps or breaks.
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(style == .solid ? resolved.onSolid : resolved.content)
            .padding(.horizontal, horizontalInset)
            .padding(.vertical, verticalInset)
            .background(fill(resolved), in: Capsule())
            .overlay {
                if style == .outline {
                    Capsule().strokeBorder(resolved.stroke, lineWidth: theme.metrics.borderWidth)
                }
            }
            .registryItem("badge")
    }

    private func fill(_ resolved: RegistryToneStyle) -> AnyShapeStyle {
        switch style {
        case .soft: resolved.softFill
        case .solid: resolved.solidFill
        case .outline: AnyShapeStyle(.clear)
        }
    }

    private var font: Font {
        switch controlSize {
        case .mini: .caption2
        case .small: .caption
        case .large, .extraLarge: .subheadline
        default: .footnote
        }
    }

    private var horizontalInset: CGFloat {
        switch controlSize {
        case .mini: theme.metrics.compactSpacing
        case .large, .extraLarge: theme.metrics.standardSpacing
        default: theme.metrics.compactSpacing * 1.5
        }
    }

    private var verticalInset: CGFloat {
        controlSize == .mini ? theme.metrics.compactSpacing / 2 : theme.metrics.compactSpacing
    }
}

private struct RegistryBadgePreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("Default").registryBadge()
                Text("Secondary").registryBadge(.secondary)
                Text("Accent").registryBadge(.accent)
            }
            HStack(spacing: 8) {
                Label("Completed", systemImage: "checkmark.seal").registryBadge(.positive)
                Label("Failed", systemImage: "xmark.octagon").registryBadge(.negative)
            }
            HStack(spacing: 8) {
                Label("Check", systemImage: "exclamationmark.triangle").registryBadge(.warning)
                Label("Note", systemImage: "info.circle").registryBadge(.info)
            }
            HStack(spacing: 8) {
                Text("14").registryBadge(.accent, style: .solid)
                Text("Draft").registryBadge(.neutral, style: .solid)
                Text("Outline").registryBadge(.neutral, style: .outline)
            }
            .controlSize(.small)
        }
        .padding()
    }
}

#Preview("Badge Variants") {
    RegistryBadgePreview()
        .tint(.indigo)
}

#Preview("Badge Dark") {
    RegistryBadgePreview()
        .tint(.indigo)
        .preferredColorScheme(.dark)
}

#Preview("Badge Right to Left") {
    Label("جديد", systemImage: "sparkles")
        .registryBadge(.accent)
        .environment(\.layoutDirection, .rightToLeft)
        .padding()
}

#Preview("Badge Accessibility Size") {
    RegistryBadgePreview()
        .tint(.indigo)
        .dynamicTypeSize(.accessibility3)
}
