//
//  RagnarokStepper.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online editable numeric stepper with flush lightweight `-` / `+` square buttons and a centered `InsetSurface` text field.
public struct RagnarokStepper: View {
    var title: String?
    @Binding var value: Int
    var range: ClosedRange<Int>
    var step: Int

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @FocusState private var isFocused: Bool
    @State private var draftText = ""

    public var body: some View {
        HStack(spacing: metrics.isLarge ? 8 : 6) {
            if let title {
                Text(title)
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
            }

            HStack(spacing: -RagnarokMetrics.borderWidth) {
                RagnarokStepperButton(
                    symbol: .minus,
                    isDisabled: !canDecrement
                ) {
                    let next = max(value - step, range.lowerBound)
                    value = next
                    draftText = String(next)
                }
                .frame(width: metrics.textFieldHeight, height: metrics.textFieldHeight)

                TextField("", text: $draftText)
                    .textFieldStyle(.plain)
                    .font(metrics.font.numeric)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .multilineTextAlignment(.center)
                    .focused($isFocused)
                    #if !os(macOS)
                    .keyboardType(.numberPad)
                    #endif
                    .padding(.horizontal, metrics.isLarge ? 6 : 4)
                    .frame(width: fieldWidth, height: metrics.textFieldHeight)
                    .background {
                        InsetSurface(isFocused: isFocused)
                    }
                    .zIndex(isFocused && isEnabled ? 1 : 0)
                    .onChange(of: value, initial: true) { _, newValue in
                        let normalized = String(newValue)
                        if draftText != normalized {
                            draftText = normalized
                        }
                    }
                    .onChange(of: isFocused) { _, focused in
                        if !focused {
                            draftText = String(value)
                        }
                    }
                    .onChange(of: draftText) { _, newText in
                        let sanitized = sanitizeDigits(newText)
                        if let parsed = Int(sanitized) {
                            let clamped = min(max(parsed, range.lowerBound), range.upperBound)
                            if value != clamped {
                                value = clamped
                            }
                            let normalized = String(clamped)
                            if draftText != normalized {
                                draftText = normalized
                            }
                        } else if sanitized.isEmpty {
                            let fallback = min(max(0, range.lowerBound), range.upperBound)
                            if value != fallback {
                                value = fallback
                            }
                        } else if sanitized != newText {
                            draftText = sanitized
                        }
                    }
                    .onSubmit {
                        draftText = String(value)
                    }

                RagnarokStepperButton(
                    symbol: .plus,
                    isDisabled: !canIncrement
                ) {
                    let next = min(value + step, range.upperBound)
                    value = next
                    draftText = String(next)
                }
                .frame(width: metrics.textFieldHeight, height: metrics.textFieldHeight)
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

    private var fieldWidth: CGFloat {
        metrics.isLarge ? 56 : 40
    }

    public init(
        _ title: String? = nil,
        value: Binding<Int>,
        in range: ClosedRange<Int>,
        step: Int = 1
    ) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
    }

    private func sanitizeDigits(_ text: String) -> String {
        let allowsNegative = range.lowerBound < 0
        var result = ""
        for (index, character) in text.enumerated() {
            if character.isNumber {
                result.append(character)
            } else if allowsNegative && character == "-" && index == 0 {
                result.append(character)
            }
        }
        return result
    }
}

// MARK: - Internal Implementation

private struct RagnarokStepperButton: View {
    enum Symbol {
        case minus
        case plus
    }

    var symbol: Symbol
    var isDisabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Color.clear
        }
        .buttonStyle(RagnarokStepperButtonStyle(symbol: symbol, isDisabled: isDisabled))
        .disabled(isDisabled)
        .accessibilityLabel(symbol == .plus ? "Increment" : "Decrement")
    }
}

private struct RagnarokStepperButtonStyle: ButtonStyle {
    var symbol: RagnarokStepperButton.Symbol
    var isDisabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        RagnarokStepperButtonBody(
            symbol: symbol,
            isDisabled: isDisabled,
            isPressed: configuration.isPressed
        )
    }
}

private struct RagnarokStepperButtonBody: View {
    var symbol: RagnarokStepperButton.Symbol
    var isDisabled: Bool
    var isPressed: Bool

    @Environment(\.controlSize) private var controlSize

    var body: some View {
        ZStack {
            Rectangle()
                .fill(backgroundColor)

            StepperSymbolShape(symbol: symbol)
                .fill(fillColor)
                .overlay {
                    StepperSymbolShape(symbol: symbol)
                        .stroke(strokeColor, lineWidth: 0.8)
                }
                .frame(width: glyphSize, height: glyphSize)
                .offset(x: isPressed ? 0.5 : 0, y: isPressed ? 0.5 : 0)
        }
        .overlay {
            Rectangle()
                .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
        }
        .contentShape(Rectangle())
    }

    private var glyphSize: CGFloat {
        RagnarokMetrics(controlSize: controlSize).isLarge ? 12 : 9
    }

    private var backgroundColor: Color {
        if isDisabled {
            return .ragnarokSurface
        }
        if isPressed {
            return Color(#colorLiteral(red: 0.7764705882, green: 0.8588235294, blue: 0.9882352941, alpha: 1)) // #C6DBFC
        }
        return .ragnarokSurface
    }

    private var fillColor: Color {
        if isDisabled {
            return Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)) // #C0C0C0
        }
        return isPressed
            ? Color(#colorLiteral(red: 0.5607843137, green: 0.7254901961, blue: 0.9803921569, alpha: 1)) // #8FB9FA
            : Color(#colorLiteral(red: 0.4549019608, green: 0.631372549, blue: 0.9294117647, alpha: 1)) // #74A1ED
    }

    private var strokeColor: Color {
        if isDisabled {
            return Color(#colorLiteral(red: 0.5882352941, green: 0.5882352941, blue: 0.5882352941, alpha: 1)) // #969696
        }
        return Color(#colorLiteral(red: 0.2549019608, green: 0.3921568627, blue: 0.6901960784, alpha: 1)) // #4164B0
    }
}

private struct StepperSymbolShape: Shape {
    var symbol: RagnarokStepperButton.Symbol

    func path(in rect: CGRect) -> Path {
        let barThickness = (rect.height * 0.24).rounded()
        let halfBar = barThickness / 2
        var path = Path()

        switch symbol {
        case .minus:
            path.addRect(
                CGRect(
                    x: rect.minX,
                    y: rect.midY - halfBar,
                    width: rect.width,
                    height: barThickness
                )
            )
        case .plus:
            let midX = rect.midX
            let midY = rect.midY
            path.move(to: CGPoint(x: midX - halfBar, y: rect.minY))
            path.addLine(to: CGPoint(x: midX + halfBar, y: rect.minY))
            path.addLine(to: CGPoint(x: midX + halfBar, y: midY - halfBar))
            path.addLine(to: CGPoint(x: rect.maxX, y: midY - halfBar))
            path.addLine(to: CGPoint(x: rect.maxX, y: midY + halfBar))
            path.addLine(to: CGPoint(x: midX + halfBar, y: midY + halfBar))
            path.addLine(to: CGPoint(x: midX + halfBar, y: rect.maxY))
            path.addLine(to: CGPoint(x: midX - halfBar, y: rect.maxY))
            path.addLine(to: CGPoint(x: midX - halfBar, y: midY + halfBar))
            path.addLine(to: CGPoint(x: rect.minX, y: midY + halfBar))
            path.addLine(to: CGPoint(x: rect.minX, y: midY - halfBar))
            path.addLine(to: CGPoint(x: midX - halfBar, y: midY - halfBar))
            path.closeSubpath()
        }

        return path
    }
}
