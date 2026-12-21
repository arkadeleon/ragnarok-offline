//
//  RagnarokComboBox.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online gel combo box selector with dual up/down triangles and a `combobox_blue` dropdown list.
public struct RagnarokComboBox<SelectionValue: Hashable & Sendable, OptionLabel: View>: View {
    @Binding var selection: SelectionValue
    var options: [SelectionValue]
    var menuEdge: VerticalEdge
    var label: (SelectionValue) -> OptionLabel

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false
    @State private var isExpanded = false

    public var body: some View {
        Button {
            isExpanded.toggle()
        } label: {
            HStack(spacing: metrics.isLarge ? 8 : 5) {
                label(selection)
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ComboChevronPairShape()
                    .fill(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .frame(width: indicatorSize.width, height: indicatorSize.height)
            }
            .padding(.horizontal, metrics.isLarge ? 12 : 8)
            .frame(minWidth: metrics.buttonMinWidth)
            .frame(height: metrics.buttonHeight)
            .background {
                GelSurface(tone: buttonTone)
            }
            .contentShape(ChamferedRectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
        .background {
            if isExpanded {
                Color.clear
                    .frame(width: 4000, height: 4000)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isExpanded = false
                    }
            }
        }
        .overlay(alignment: popupAlignment) {
            if isExpanded {
                RagnarokComboDropdownPanel(
                    options: options,
                    selection: $selection,
                    dismiss: { isExpanded = false },
                    label: label
                )
                .offset(y: popupVerticalOffset)
            }
        }
        .zIndex(isExpanded ? 100 : 0)
        .onKeyPress(.escape) {
            guard isExpanded else {
                return .ignored
            }
            isExpanded = false
            return .handled
        }
        .onChange(of: isEnabled) { _, enabled in
            if !enabled {
                isExpanded = false
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var indicatorSize: CGSize {
        metrics.isLarge ? CGSize(width: 8, height: 12) : CGSize(width: 6, height: 9)
    }

    private var popupAlignment: Alignment {
        menuEdge == .top ? .bottomLeading : .topLeading
    }

    private var popupVerticalOffset: CGFloat {
        let distance = metrics.buttonHeight + 2
        return menuEdge == .top ? -distance : distance
    }

    private var buttonTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        return (isHovering || isExpanded) ? .iceBlue : .silver
    }

    public init(
        selection: Binding<SelectionValue>,
        options: [SelectionValue],
        menuEdge: VerticalEdge = .bottom,
        @ViewBuilder label: @escaping (SelectionValue) -> OptionLabel
    ) {
        self._selection = selection
        self.options = options
        self.menuEdge = menuEdge
        self.label = label
    }
}

extension RagnarokComboBox where OptionLabel == Text {
    public init(
        selection: Binding<SelectionValue>,
        options: [SelectionValue],
        menuEdge: VerticalEdge = .bottom,
        title: @escaping (SelectionValue) -> String
    ) {
        self._selection = selection
        self.options = options
        self.menuEdge = menuEdge
        self.label = { Text(title($0)) }
    }
}

// MARK: - Internal Implementation

/// Classic `combobox_blue` / `UIComboBox` popup list panel.
private struct RagnarokComboDropdownPanel<SelectionValue: Hashable & Sendable, OptionLabel: View>: View {
    var options: [SelectionValue]
    @Binding var selection: SelectionValue
    var dismiss: () -> Void
    var label: (SelectionValue) -> OptionLabel

    @Environment(\.controlSize) private var controlSize

    @State private var hoveredOption: SelectionValue?

    var body: some View {
        let listContent = VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let isSelected = selection == option
                let isHovered = hoveredOption == option

                Button {
                    selection = option
                    dismiss()
                } label: {
                    label(option)
                        .font(metrics.font.body)
                        .foregroundStyle(.ragnarokTextPrimary)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, metrics.isLarge ? 10 : 6)
                        .frame(height: rowHeight)
                        .background {
                            if isSelected || isHovered {
                                SelectionHighlight(prominence: isSelected ? .prominent : .subtle)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    if hovering {
                        hoveredOption = option
                    } else if hoveredOption == option {
                        hoveredOption = nil
                    }
                }
            }
        }

        Group {
            if CGFloat(options.count) * rowHeight > maxListHeight {
                ScrollView {
                    listContent
                }
                .frame(height: maxListHeight)
            } else {
                listContent
            }
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity)
        .background {
            Rectangle()
                .fill(Color(#colorLiteral(red: 0.9450980392, green: 0.9647058824, blue: 0.9960784314, alpha: 1)))
        }
        .overlay {
            Rectangle()
                .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var rowHeight: CGFloat {
        metrics.isLarge ? 32 : 18
    }

    private var maxListHeight: CGFloat {
        metrics.isLarge ? 224 : 144
    }
}

private struct ComboChevronPairShape: Shape {
    func path(in rect: CGRect) -> Path {
        let gap = rect.height * 0.22
        let triangleHeight = (rect.height - gap) / 2
        var path = Path()

        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + triangleHeight))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + triangleHeight))
        path.closeSubpath()

        path.move(to: CGPoint(x: rect.minX, y: rect.maxY - triangleHeight))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - triangleHeight))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}
