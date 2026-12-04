import SwiftUI
import SweetUIFoundations

/// A card for a native SwiftUI `GroupBox`: the label is a header band and the content is the
/// body, in one outline with a rule between the two. A `GroupBox` with no label is a card with
/// no band.
///
/// A tone tints the header band and the outline. Give the label a symbol or a word that
/// carries the same meaning. For rows with rules between them, or for a band below the body,
/// use a list group.
public struct RegistryCardStyle: GroupBoxStyle {
    @Environment(\.registryTheme) private var theme
    @Environment(\.registryTonePalette) private var palette

    private let tone: RegistryTone?

    /// - Parameter tone: The tone of the header band and of the outline, or `nil` for a
    ///   neutral card.
    public init(_ tone: RegistryTone? = nil) {
        self.tone = tone
    }

    public func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.metrics.cardRadius, style: .continuous)
        let toned = tone.map { $0.style(theme: theme, palette: palette) }

        VStack(alignment: .leading, spacing: 0) {
            Group(subviews: configuration.label) { parts in
                if !parts.isEmpty {
                    HStack(spacing: theme.metrics.compactSpacing) { parts }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(toned?.content ?? AnyShapeStyle(.primary))
                        .padding(.horizontal, theme.metrics.standardSpacing)
                        .padding(.vertical, theme.metrics.compactSpacing * 1.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(toned?.softFill ?? AnyShapeStyle(theme.surface))
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(toned?.stroke ?? AnyShapeStyle(theme.border))
                                .frame(height: theme.metrics.borderWidth)
                        }
                        .accessibilityAddTraits(.isHeader)
                }
            }

            VStack(alignment: .leading, spacing: theme.metrics.standardSpacing) {
                configuration.content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(theme.metrics.standardSpacing)
        }
        .background(theme.surface(at: .lowest))
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(toned?.stroke ?? AnyShapeStyle(theme.border), lineWidth: theme.metrics.borderWidth)
        }
        .registryItem("card")
    }
}

public extension GroupBoxStyle where Self == RegistryCardStyle {
    /// A neutral card: the label as a header band, the content as the body.
    static var registryCard: RegistryCardStyle { RegistryCardStyle() }

    /// A card whose header band and outline take a tone.
    static func registryCard(_ tone: RegistryTone) -> RegistryCardStyle {
        RegistryCardStyle(tone)
    }
}

private struct RegistryCardStylePreview: View {
    var body: some View {
        VStack(spacing: 16) {
            GroupBox {
                LabeledContent("Plan", value: "Premium")
                LabeledContent("Renews", value: "12 September")
            } label: {
                Label("Subscription", systemImage: "creditcard")
            }
            .groupBoxStyle(.registryCard)

            GroupBox {
                Text("The payment did not go through. Check the card and try again.")
            } label: {
                Label("Payment failed", systemImage: "xmark.octagon")
            }
            .groupBoxStyle(.registryCard(.negative))

            GroupBox {
                Text("A card with no label has no header band.")
            }
            .groupBoxStyle(.registryCard)
        }
        .padding()
    }
}

#Preview("Card") {
    RegistryCardStylePreview()
        .tint(.indigo)
}

#Preview("Card Dark") {
    RegistryCardStylePreview()
        .tint(.indigo)
        .preferredColorScheme(.dark)
}

#Preview("Card Right to Left") {
    RegistryCardStylePreview()
        .tint(.indigo)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("Card Accessibility Size") {
    RegistryCardStylePreview()
        .tint(.indigo)
        .dynamicTypeSize(.accessibility3)
}
