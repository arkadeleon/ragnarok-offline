//
//  RagnarokMenu.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic Ragnarok Online gel menu trigger with a `UIMenuWnd`-styled popup menu.
public struct RagnarokMenu<Label: View, MenuContent: View>: View {
    var menuEdge: VerticalEdge
    var label: () -> Label
    var content: () -> MenuContent

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false
    @State private var isPresented = false

    public var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            HStack(spacing: metrics.isLarge ? 8 : 5) {
                label()
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)

                MenuChevronShape()
                    .fill(isEnabled ? .ragnarokTextAccent : .ragnarokTextDisabled)
                    .frame(width: indicatorSize.width, height: indicatorSize.height)
                    .scaleEffect(y: chevronPointsUp ? -1 : 1)
            }
            .padding(.horizontal, metrics.isLarge ? 12 : 8)
            .frame(minWidth: metrics.buttonMinWidth)
            .frame(height: metrics.buttonHeight)
            .background {
                GelSurface(tone: surfaceTone)
            }
            .contentShape(ChamferedRectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
        .ragnarokTouchTarget()
        .background {
            if isPresented {
                Color.clear
                    .frame(width: 4000, height: 4000)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isPresented = false
                    }
            }
        }
        .overlay(alignment: popupAlignment) {
            if isPresented {
                RagnarokMenuPanel(dismiss: { isPresented = false }) {
                    content()
                }
                .offset(y: popupVerticalOffset)
            }
        }
        .zIndex(isPresented ? 100 : 0)
        .onKeyPress(.escape) {
            guard isPresented else {
                return .ignored
            }
            isPresented = false
            return .handled
        }
        .onChange(of: isEnabled) { _, enabled in
            if !enabled {
                isPresented = false
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        return (isHovering || isPresented) ? .iceBlue : .silver
    }

    private var indicatorSize: CGSize {
        metrics.isLarge ? CGSize(width: 8, height: 5) : CGSize(width: 6, height: 4)
    }

    private var chevronPointsUp: Bool {
        (menuEdge == .top) != isPresented
    }

    private var popupAlignment: Alignment {
        menuEdge == .top ? .bottomLeading : .topLeading
    }

    private var popupVerticalOffset: CGFloat {
        let gap: CGFloat = 2
        let anchorHeight = max(metrics.buttonHeight, metrics.minTouchTarget)
        let touchInset = (anchorHeight - metrics.buttonHeight) / 2
        let distance = metrics.buttonHeight + touchInset + gap
        return menuEdge == .top ? -distance : distance
    }

    public init(
        menuEdge: VerticalEdge = .bottom,
        @ViewBuilder content: @escaping () -> MenuContent,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.menuEdge = menuEdge
        self.content = content
        self.label = label
    }
}

extension RagnarokMenu where Label == Text {
    public init(
        _ title: String,
        menuEdge: VerticalEdge = .bottom,
        @ViewBuilder content: @escaping () -> MenuContent
    ) {
        self.menuEdge = menuEdge
        self.label = { Text(title) }
        self.content = content
    }
}

/// Classic `UIMenuWnd` popup container (`sysboxs_*` white rounded box, 1pt gray border, light-blue hover bar).
private struct RagnarokMenuPanel<Content: View>: View {
    var dismiss: () -> Void
    var content: () -> Content

    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        RagnarokMenuLayout(minWidth: minWidth) {
            content()
        }
        .buttonStyle(RagnarokMenuItemButtonStyle(dismiss: dismiss))
        .padding(.vertical, metrics.isLarge ? 4 : 3)
        .background {
            shape
                .fill(.ragnarokSurface)
        }
        .overlay {
            shape
                .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
        }
        .shadow(
            color: Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.16)),
            radius: 2,
            x: 1,
            y: 2
        )
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var cornerRadius: CGFloat {
        4
    }

    private var minWidth: CGFloat {
        metrics.isLarge ? 164 : 112
    }

    init(
        dismiss: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.dismiss = dismiss
        self.content = content
    }
}

/// Measures all menu rows at their ideal widths, then stretches every row and divider to the widest width.
private struct RagnarokMenuLayout: Layout {
    var minWidth: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        var width = minWidth
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            width = max(width, size.width)
        }

        let itemProposal = ProposedViewSize(width: width, height: nil)
        for subview in subviews {
            totalHeight += subview.sizeThatFits(itemProposal).height
        }

        return CGSize(width: width, height: totalHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let itemProposal = ProposedViewSize(width: bounds.width, height: nil)
        var y = bounds.minY

        for subview in subviews {
            let size = subview.sizeThatFits(itemProposal)
            subview.place(
                at: CGPoint(x: bounds.minX, y: y),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: bounds.width, height: size.height)
            )
            y += size.height
        }
    }
}

private struct RagnarokMenuItemButtonStyle: PrimitiveButtonStyle {
    var dismiss: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.trigger()
            dismiss()
        } label: {
            configuration.label
        }
        .buttonStyle(RagnarokMenuItemRowStyle(role: configuration.role))
    }
}

private struct RagnarokMenuItemRowStyle: ButtonStyle {
    var role: ButtonRole?

    func makeBody(configuration: Configuration) -> some View {
        RagnarokMenuItemRowBody(configuration: configuration, role: role)
    }
}

private struct RagnarokMenuItemRowBody: View {
    var configuration: ButtonStyle.Configuration
    var role: ButtonRole?

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        let highlighted = isEnabled && (isHovering || configuration.isPressed)

        configuration.label
            .font(metrics.font.body)
            .foregroundStyle(textColor)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, metrics.isLarge ? 12 : 8)
            .frame(height: rowHeight)
            .background {
                if highlighted {
                    SelectionHighlight(prominence: configuration.isPressed ? .prominent : .subtle)
                        .padding(.horizontal, 3)
                        .padding(.vertical, 1)
                }
            }
            .contentShape(Rectangle())
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var rowHeight: CGFloat {
        metrics.isLarge ? 32 : 18
    }

    private var textColor: Color {
        if !isEnabled {
            return .ragnarokTextDisabled
        }
        if role == .destructive {
            return .ragnarokDanger
        }
        return .ragnarokTextPrimary
    }
}

private struct MenuChevronShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
