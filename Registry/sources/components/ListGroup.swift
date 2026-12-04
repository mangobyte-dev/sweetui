import SwiftUI
import SweetUIFoundations

/// Rows in one outlined container with a rule between each two, and an optional band above and
/// below the rows. iOS draws this grouping only inside a `List` or a `Form`. A list group
/// stands in a stack or a scroll view, lays its rows side by side as well, and takes a tone.
///
/// Each view of the content is one row. A row that acts is a `Button` or a `NavigationLink`
/// with ``SwiftUI/View/registryListGroupRowButton()``: the whole row is then the target. Give
/// a row that performs an action the tint (`.foregroundStyle(.tint)`), as a button in a `List`
/// has. A row that opens a page keeps the primary colour and shows a chevron at its far end.
public struct ListGroup<Header: View, Content: View, Footer: View>: View {
    @Environment(\.registryTheme) private var theme
    @Environment(\.registryTonePalette) private var palette
    @Environment(\.controlSize) private var controlSize

    private let axis: Axis
    private var tone: RegistryTone?
    private let header: Header
    private let content: Content
    private let footer: Footer

    /// - Parameters:
    ///   - axis: `.vertical` stacks the rows; `.horizontal` lays them side by side with equal
    ///     heights.
    ///   - content: The rows, one view for each row.
    ///   - header: The band above the rows. Its first view names the group, and VoiceOver reads
    ///     that view as a heading. A control beside the title keeps its own traits.
    ///   - footer: The band below the rows, for secondary text.
    public init(
        _ axis: Axis = .vertical,
        @ViewBuilder content: () -> Content,
        @ViewBuilder header: () -> Header,
        @ViewBuilder footer: () -> Footer
    ) {
        self.axis = axis
        self.header = header()
        self.content = content()
        self.footer = footer()
    }

    /// Tints the header band and the outline with a tone. The rows stay neutral. Give the
    /// header a symbol or a word that carries the same meaning.
    public func registryTone(_ tone: RegistryTone?) -> Self {
        var copy = self
        copy.tone = tone
        return copy
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: theme.metrics.cardRadius, style: .continuous)
        let toned = tone.map { $0.style(theme: theme, palette: palette) }

        VStack(spacing: 0) {
            Group(subviews: header) { parts in
                if !parts.isEmpty {
                    HStack(spacing: theme.metrics.compactSpacing) {
                        // The first view is the title, and only the title is the heading. A
                        // trait on the whole band made a button in the band a heading too.
                        ForEach(parts) { part in
                            if part.id == parts.first?.id {
                                part.accessibilityAddTraits(.isHeader)
                            } else {
                                part
                            }
                        }
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(toned?.content ?? AnyShapeStyle(.primary))
                    .padding(rowInsets)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(toned?.softFill ?? AnyShapeStyle(theme.surface))
                    .overlay(alignment: .bottom) { rule(toned, axis: .horizontal) }
                }
            }

            rows(toned)

            Group(subviews: footer) { parts in
                if !parts.isEmpty {
                    HStack(spacing: theme.metrics.compactSpacing) { parts }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(rowInsets)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.surface)
                        .overlay(alignment: .top) { rule(toned, axis: .horizontal) }
                }
            }
        }
        .background(theme.surface(at: .lowest))
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(toned?.stroke ?? AnyShapeStyle(theme.border), lineWidth: theme.metrics.borderWidth)
        }
        .environment(\.registryListGroupRowInsets, rowInsets)
        .registryItem("list-group")
    }

    private func rows(_ toned: RegistryToneStyle?) -> some View {
        let layout = axis == .vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))

        return layout {
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    row
                        .padding(row.containerValues.registryListGroupRowInsets ?? rowInsets)
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: axis == .horizontal ? .infinity : nil,
                            alignment: .leading
                        )
                        // The rule stands at the leading edge of every row but the first.
                        .overlay(alignment: axis == .vertical ? .top : .leading) {
                            if row.id != rows.first?.id {
                                rule(toned, axis: axis == .vertical ? .horizontal : .vertical)
                            }
                        }
                }
            }
        }
        // Rows side by side take the height of the tallest row.
        .fixedSize(horizontal: false, vertical: axis == .horizontal)
    }

    private func rule(_ toned: RegistryToneStyle?, axis: Axis) -> some View {
        Rectangle()
            .fill(toned?.stroke ?? AnyShapeStyle(theme.border))
            .frame(
                width: axis == .vertical ? theme.metrics.borderWidth : nil,
                height: axis == .horizontal ? theme.metrics.borderWidth : nil
            )
    }

    private var rowInsets: EdgeInsets {
        let horizontal: CGFloat
        let vertical: CGFloat
        switch controlSize {
        case .mini, .small:
            horizontal = theme.metrics.compactSpacing * 1.5
            vertical = theme.metrics.compactSpacing
        case .large, .extraLarge:
            horizontal = theme.metrics.standardSpacing * 1.25
            vertical = theme.metrics.standardSpacing
        default:
            horizontal = theme.metrics.standardSpacing
            vertical = theme.metrics.compactSpacing * 1.5
        }
        return EdgeInsets(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal)
    }
}

public extension ListGroup where Header == EmptyView, Footer == EmptyView {
    /// A list group with rows only.
    init(_ axis: Axis = .vertical, @ViewBuilder content: () -> Content) {
        self.init(axis, content: content, header: { EmptyView() }, footer: { EmptyView() })
    }
}

public extension ListGroup where Footer == EmptyView {
    /// A list group with a header band.
    init(_ axis: Axis = .vertical, @ViewBuilder content: () -> Content, @ViewBuilder header: () -> Header) {
        self.init(axis, content: content, header: header, footer: { EmptyView() })
    }
}

public extension ListGroup where Header == EmptyView {
    /// A list group with a footer band.
    init(_ axis: Axis = .vertical, @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.init(axis, content: content, header: { EmptyView() }, footer: footer)
    }
}

public extension View {
    /// Makes a `Button` or a `NavigationLink` fill its row of a ``ListGroup``: the whole row is
    /// the target, at least 44 points high, and the row shows the press.
    func registryListGroupRowButton() -> some View {
        buttonStyle(RegistryListGroupRowButtonStyle())
            .containerValue(\.registryListGroupRowInsets, EdgeInsets())
    }

    /// Replaces the insets of one row of a ``ListGroup``, for a row that draws to its edges.
    func registryListGroupRowInsets(_ insets: EdgeInsets) -> some View {
        containerValue(\.registryListGroupRowInsets, insets)
    }
}

/// The style of a row that acts. The row keeps the insets of its group inside the target.
public struct RegistryListGroupRowButtonStyle: ButtonStyle {
    @Environment(\.registryTheme) private var theme
    @Environment(\.registryListGroupRowInsets) private var insets
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(insets)
            .frame(maxWidth: .infinity, minHeight: RegistryMetrics.minimumHitSize, alignment: .leading)
            .background(configuration.isPressed ? theme.surface : .clear)
            .contentShape(.rect)
            .opacity(isEnabled ? 1 : theme.disabledOpacity)
    }
}

public extension EnvironmentValues {
    /// The insets that the enclosing ``ListGroup`` gives its rows.
    @Entry var registryListGroupRowInsets = EdgeInsets()
}

public extension ContainerValues {
    /// The insets of one row, when the row does not take the insets of its group.
    @Entry var registryListGroupRowInsets: EdgeInsets?
}

private struct ListGroupPreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ListGroup {
                Text("An item")
                LabeledContent("A second item") {
                    Text("14").registryBadge(.accent, style: .solid)
                }
                Button {
                } label: {
                    Label("A row that acts", systemImage: "arrow.forward")
                }
                .registryListGroupRowButton()
                .foregroundStyle(.tint)
            } header: {
                Text("Featured")
            } footer: {
                Text("Updated 2 days ago")
            }

            ListGroup(.horizontal) {
                Text("An item")
                Text("A second item")
                Text("A third item")
            }

            ListGroup {
                Text("The import ended with no error.")
            } header: {
                Label("Done", systemImage: "checkmark.seal")
            }
            .registryTone(.positive)
        }
        .padding()
    }
}

#Preview("List Group") {
    ListGroupPreview()
        .tint(.indigo)
}

#Preview("List Group Dark") {
    ListGroupPreview()
        .tint(.indigo)
        .preferredColorScheme(.dark)
}

#Preview("List Group Right to Left") {
    ListGroup {
        Text("المصدر")
        Text("الطبعة")
    } header: {
        Text("الكتاب")
    }
    .environment(\.layoutDirection, .rightToLeft)
    .padding()
}

#Preview("List Group Accessibility Size") {
    ListGroupPreview()
        .tint(.indigo)
        .dynamicTypeSize(.accessibility3)
}
