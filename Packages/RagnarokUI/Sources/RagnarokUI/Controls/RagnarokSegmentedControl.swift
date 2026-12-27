//
//  RagnarokSegmentedControl.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online multi-segment gel selector with tightly joined chamfered segments and an ice-blue active state.
public struct RagnarokSegmentedControl<SelectionValue: Hashable & Sendable, SegmentLabel: View>: View {
    @Binding var selection: SelectionValue
    var options: [SelectionValue]
    var label: (SelectionValue) -> SegmentLabel

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                if index > 0 {
                    Rectangle()
                        .fill(borderGradient)
                        .frame(width: RagnarokMetrics.borderWidth)
                }

                SegmentButton(isSelected: selection == option, corners: corners(for: index)) {
                    selection = option
                } label: {
                    label(option)
                }
            }
        }
        .frame(height: metrics.buttonHeight)
        .clipShape(ChamferedRectangle(chamfer: RagnarokMetrics.controlCornerRadius))
        .overlay {
            ChamferedRectangle(chamfer: RagnarokMetrics.controlCornerRadius)
                .strokeBorder(borderGradient, lineWidth: RagnarokMetrics.borderWidth)
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var borderGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1)), location: 0.0),
                .init(color: Color(#colorLiteral(red: 0.6941176471, green: 0.6941176471, blue: 0.6941176471, alpha: 1)), location: 0.72),
                .init(color: Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1)), location: 1.0),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func corners(for index: Int) -> ChamferedCorners {
        if options.count <= 1 {
            return .all
        }
        if index == 0 {
            return .leading
        }
        if index == options.count - 1 {
            return .trailing
        }
        return []
    }

    public init(
        selection: Binding<SelectionValue>,
        options: [SelectionValue],
        @ViewBuilder label: @escaping (SelectionValue) -> SegmentLabel
    ) {
        self._selection = selection
        self.options = options
        self.label = label
    }
}

extension RagnarokSegmentedControl where SegmentLabel == Text {
    public init(
        selection: Binding<SelectionValue>,
        options: [SelectionValue],
        title: @escaping (SelectionValue) -> String
    ) {
        self._selection = selection
        self.options = options
        self.label = { Text(title($0)) }
    }
}

// MARK: - Internal Implementation

private struct SegmentButton<SegmentLabel: View>: View {
    var isSelected: Bool
    var corners: ChamferedCorners
    var action: () -> Void
    @ViewBuilder var label: () -> SegmentLabel

    var body: some View {
        Button(action: action) {
            label()
        }
        .buttonStyle(SegmentButtonStyle(isSelected: isSelected, corners: corners))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

private struct SegmentButtonStyle: ButtonStyle {
    var isSelected: Bool
    var corners: ChamferedCorners

    func makeBody(configuration: Configuration) -> some View {
        SegmentButtonBody(configuration: configuration, isSelected: isSelected, corners: corners)
    }
}

private struct SegmentButtonBody: View {
    var configuration: ButtonStyle.Configuration
    var isSelected: Bool
    var corners: ChamferedCorners

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let isHighlighted = (isSelected || configuration.isPressed) && isEnabled

        configuration.label
            .font(metrics.font.body)
            .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
            .lineLimit(1)
            .shadow(
                color: isHighlighted ? Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.78)) : .clear,
                radius: 0,
                x: -0.5,
                y: -0.5
            )
            .offset(
                x: isHighlighted ? 0.5 : 0,
                y: isHighlighted ? 0.5 : 0
            )
            .padding(.horizontal, metrics.isLarge ? 12 : 8)
            .frame(minWidth: metrics.isLarge ? 48 : 36, maxWidth: .infinity)
            .frame(height: metrics.buttonHeight)
            .background {
                GelSurface(
                    tone: surfaceTone,
                    chamfer: RagnarokMetrics.controlCornerRadius,
                    corners: corners,
                    showsBorder: false
                )
            }
            .contentShape(Rectangle())
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        if isSelected || configuration.isPressed {
            return .iceBlue
        }
        return .silver
    }
}
