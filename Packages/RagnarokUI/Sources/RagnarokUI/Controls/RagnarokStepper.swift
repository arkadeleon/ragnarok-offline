//
//  RagnarokStepper.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online numeric stepper with flanking `-` / `+` gel buttons and a centered inset readout.
public struct RagnarokStepper<Value: Strideable>: View where Value.Stride: SignedNumeric {
    var title: String?
    @Binding var value: Value
    var range: ClosedRange<Value>
    var step: Value.Stride
    var formatValue: (Value) -> String

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        HStack(spacing: metrics.isLarge ? 8 : 6) {
            if let title {
                Text(title)
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
            }

            HStack(spacing: 0) {
                RagnarokIconButton(.minus, chamferedCorners: .leading) {
                    let next = value.advanced(by: -step)
                    value = next < range.lowerBound ? range.lowerBound : next
                }
                .disabled(!canDecrement)
                .accessibilityLabel("Decrement")

                Text(formatValue(value))
                    .font(metrics.font.numeric)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .padding(.horizontal, metrics.isLarge ? 8 : 5)
                    .frame(minWidth: readoutMinWidth)
                    .frame(height: metrics.buttonHeight)
                    .background(isEnabled ? .ragnarokSurfaceSubtle : Color(#colorLiteral(red: 0.9019607843, green: 0.9019607843, blue: 0.9019607843, alpha: 1)))
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1)))
                            .frame(height: RagnarokMetrics.borderWidth)
                    }
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1)))
                            .frame(height: RagnarokMetrics.borderWidth)
                    }

                RagnarokIconButton(.plus, chamferedCorners: .trailing) {
                    let next = value.advanced(by: step)
                    value = next > range.upperBound ? range.upperBound : next
                }
                .disabled(!canIncrement)
                .accessibilityLabel("Increment")
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var canDecrement: Bool {
        isEnabled && value > range.lowerBound
    }

    private var canIncrement: Bool {
        isEnabled && value < range.upperBound
    }

    private var readoutMinWidth: CGFloat {
        metrics.isLarge ? 56 : 40
    }

    public init(
        _ title: String? = nil,
        value: Binding<Value>,
        in range: ClosedRange<Value>,
        step: Value.Stride = 1,
        formatValue: @escaping (Value) -> String = { "\($0)" }
    ) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
        self.formatValue = formatValue
    }
}
