//
//  RagnarokRadioButton.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online radio button (`radiobtn_off.bmp` / `radiobtn_on.bmp`): dark-bordered white circle with an ice-blue glass orb center when selected.
public struct RagnarokRadioButton<SelectionValue: Hashable & Sendable, Label: View>: View {
    var value: SelectionValue
    @Binding var selection: SelectionValue
    var label: () -> Label

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovering = false

    public var body: some View {
        Button {
            selection = value
        } label: {
            HStack(spacing: metrics.isLarge ? 8 : 6) {
                ZStack {
                    Circle()
                        .fill(isEnabled ? .ragnarokSurface : Color(#colorLiteral(red: 0.9019607843, green: 0.9019607843, blue: 0.9019607843, alpha: 1)))
                        .overlay {
                            Circle()
                                .strokeBorder(outerBorderColor, lineWidth: RagnarokMetrics.borderWidth)
                        }

                    if isSelected {
                        OrbSurface(
                            tone: isEnabled ? .iceBlue : .disabled,
                            showsBorder: false
                        )
                        .frame(width: orbDiameter, height: orbDiameter)
                    }
                }
                .frame(width: metrics.radioSize, height: metrics.radioSize)

                label()
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
            }
            .padding(.horizontal, metrics.isLarge ? 4 : 2)
            .padding(.vertical, metrics.isLarge ? 4 : 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var isSelected: Bool {
        selection == value
    }

    private var outerBorderColor: Color {
        if !isEnabled {
            return Color(#colorLiteral(red: 0.65, green: 0.65, blue: 0.65, alpha: 1))
        }
        if isHovering {
            return .ragnarokBorderAccent
        }
        return Color(#colorLiteral(red: 0.12, green: 0.12, blue: 0.12, alpha: 1))
    }

    private var orbDiameter: CGFloat {
        metrics.radioSize - (metrics.isLarge ? 6 : 4)
    }

    public init(
        value: SelectionValue,
        selection: Binding<SelectionValue>,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.value = value
        self._selection = selection
        self.label = label
    }
}

extension RagnarokRadioButton where Label == Text {
    public init(
        _ title: String,
        value: SelectionValue,
        selection: Binding<SelectionValue>
    ) {
        self.value = value
        self._selection = selection
        self.label = {
            Text(title)
        }
    }
}
