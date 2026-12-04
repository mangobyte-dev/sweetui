import SwiftUI
import SweetUIFoundations

/// Related facts side by side in one outlined shape, with a rule between each two. iOS has no
/// native control for a group of badges: `ControlGroup` is for controls, and a row of single
/// badges parts the facts that belong together. A separator character between facts ("3 · 12")
/// is text, so a screen reader speaks it and a translator moves it; the rule here is drawn.
///
/// Each view of the content is one segment. The group is one line: its text gets shorter
/// before the group grows past the width that it is given. `controlSize` sets the size.
public struct BadgeGroup<Content: View>: View {
    @Environment(\.registryTheme) private var theme
    @Environment(\.controlSize) private var controlSize

    private let content: Content

    /// - Parameter content: The facts, one `Text` or `Label` for each segment.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.metrics.compactRadius, style: .continuous)

        HStack(spacing: 0) {
            Group(subviews: content) { segments in
                ForEach(segments) { segment in
                    segment
                        .padding(.horizontal, horizontalInset)
                        .padding(.vertical, verticalInset)
                        .overlay(alignment: .leading) {
                            // The rule stands at the leading edge of every segment but the first.
                            if segment.id != segments.first?.id {
                                Rectangle()
                                    .fill(theme.border)
                                    .frame(width: theme.metrics.borderWidth)
                            }
                        }
                }
            }
        }
        .font(font.weight(.medium))
        .lineLimit(1)
        .foregroundStyle(.primary)
        .overlay {
            shape.stroke(theme.border, lineWidth: theme.metrics.borderWidth)
        }
        // One element: the facts read in their order, with no word for the rules.
        .accessibilityElement(children: .combine)
        .registryItem("badge-group")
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
        case .mini, .small: theme.metrics.compactSpacing
        case .large, .extraLarge: theme.metrics.standardSpacing
        default: theme.metrics.compactSpacing * 1.5
        }
    }

    private var verticalInset: CGFloat {
        switch controlSize {
        case .large, .extraLarge: theme.metrics.compactSpacing * 1.5
        default: theme.metrics.compactSpacing
        }
    }
}

private struct BadgeGroupPreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            BadgeGroup {
                Text("Sources 3")
                Text("Works 12")
            }
            .controlSize(.large)

            BadgeGroup {
                Text("Class 8")
                Text("Died 198")
                Label("Mecca", systemImage: "mappin")
            }

            BadgeGroup {
                Text("Places 5")
                Text("Chains 7")
            }
            .controlSize(.small)

            BadgeGroup {
                Text("Weak")
            }
            .controlSize(.mini)
        }
        .padding()
    }
}

#Preview("Badge Group") {
    BadgeGroupPreview()
        .tint(.indigo)
}

#Preview("Badge Group Dark") {
    BadgeGroupPreview()
        .tint(.indigo)
        .preferredColorScheme(.dark)
}

#Preview("Badge Group Right to Left") {
    BadgeGroup {
        Text("المصادر 3")
        Text("الأصول 12")
    }
    .environment(\.layoutDirection, .rightToLeft)
    .padding()
}

#Preview("Badge Group Accessibility Size") {
    BadgeGroupPreview()
        .tint(.indigo)
        .dynamicTypeSize(.accessibility3)
}
