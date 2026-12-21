//
//  RagnarokNumberField.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online numeric/currency input (`UIEditCtrl_Currency` + `txtup_btn` / `txtdown_btn`) with grouping separators, range clamping, optional Zeny tier coloring, and stacked spin buttons.
public struct RagnarokNumberField: View {
    @Binding var value: Int
    var range: ClosedRange<Int>
    var step: Int
    var usesGroupingSeparator: Bool
    var currencyColoring: Bool
    var showsSpinButtons: Bool

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @FocusState private var isFocused: Bool
    @State private var draftText = ""

    public var body: some View {
        HStack(spacing: -RagnarokMetrics.borderWidth) {
            TextField("", text: $draftText)
                .textFieldStyle(.plain)
                .font(metrics.font.numeric)
                .foregroundStyle(valueColor)
                .multilineTextAlignment(.trailing)
                .focused($isFocused)
                .padding(.horizontal, metrics.isLarge ? 8 : 6)
                .frame(height: metrics.textFieldHeight)
                .background {
                    InsetSurface(isFocused: isFocused && isEnabled)
                }
                .zIndex(isFocused && isEnabled ? 1 : 0)
                .onAppear {
                    draftText = formatted(value)
                }
                .onChange(of: value) { _, newValue in
                    let formattedValue = formatted(newValue)
                    if draftText != formattedValue {
                        draftText = formattedValue
                    }
                }
                .onChange(of: isFocused) { _, focused in
                    if !focused {
                        draftText = formatted(value)
                    }
                }
                .onChange(of: draftText) { _, newText in
                    let sanitized = sanitizeDigits(newText)
                    if let parsed = Int(sanitized) {
                        let clamped = min(max(parsed, range.lowerBound), range.upperBound)
                        if value != clamped {
                            value = clamped
                        }
                        let normalized = formatted(clamped)
                        if draftText != normalized {
                            draftText = normalized
                        }
                    } else if sanitized.isEmpty {
                        let fallback = min(max(0, range.lowerBound), range.upperBound)
                        if value != fallback {
                            value = fallback
                        }
                    }
                }
                .onSubmit {
                    draftText = formatted(value)
                }

            if showsSpinButtons {
                VStack(spacing: 0) {
                    SpinArrowButton(
                        pointsUp: true,
                        isDisabled: !isEnabled || value >= range.upperBound
                    ) {
                        value = min(value + step, range.upperBound)
                    }

                    Rectangle()
                        .fill(.ragnarokBorder)
                        .frame(height: RagnarokMetrics.borderWidth)

                    SpinArrowButton(
                        pointsUp: false,
                        isDisabled: !isEnabled || value <= range.lowerBound
                    ) {
                        value = max(value - step, range.lowerBound)
                    }
                }
                .frame(width: spinButtonWidth, height: metrics.textFieldHeight)
                .overlay {
                    Rectangle()
                        .strokeBorder(.ragnarokBorder, lineWidth: RagnarokMetrics.borderWidth)
                }
            }
        }
        .opacity(isEnabled ? 1 : 0.75)
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var spinButtonWidth: CGFloat {
        metrics.isLarge ? 24 : 18
    }

    private var valueColor: Color {
        if !isEnabled {
            return .ragnarokTextDisabled
        }
        guard currencyColoring else {
            return .ragnarokTextPrimary
        }
        let magnitude = abs(value)
        switch magnitude {
        case ..<10_000:
            return .ragnarokTextPrimary
        case 10_000..<100_000:
            return Color(#colorLiteral(red: 0.06274509804, green: 0.2588235294, blue: 0.6549019608, alpha: 1))
        case 100_000..<1_000_000:
            return Color(#colorLiteral(red: 0.4509803922, green: 0.1450980392, blue: 0.6549019608, alpha: 1))
        case 1_000_000..<10_000_000:
            return Color(#colorLiteral(red: 0.0862745098, green: 0.4862745098, blue: 0.168627451, alpha: 1))
        case 10_000_000..<100_000_000:
            return Color(#colorLiteral(red: 0.7843137255, green: 0.1490196078, blue: 0.1490196078, alpha: 1))
        default:
            return Color(#colorLiteral(red: 0.8549019608, green: 0.3215686275, blue: 0.04705882353, alpha: 1))
        }
    }

    public init(
        value: Binding<Int>,
        in range: ClosedRange<Int> = 0...999_999_999,
        step: Int = 1,
        usesGroupingSeparator: Bool = true,
        currencyColoring: Bool = false,
        showsSpinButtons: Bool = true
    ) {
        self._value = value
        self.range = range
        self.step = max(1, step)
        self.usesGroupingSeparator = usesGroupingSeparator
        self.currencyColoring = currencyColoring
        self.showsSpinButtons = showsSpinButtons
    }

    private func formatted(_ number: Int) -> String {
        if usesGroupingSeparator {
            return number.formatted(.number.grouping(.automatic))
        }
        return String(number)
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

/// Stacked micro spin button modeled after `txtup_btn_a/b/c` and `txtdown_btn_a/b/c`.
private struct SpinArrowButton: View {
    var pointsUp: Bool
    var isDisabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Color.clear
        }
        .buttonStyle(SpinArrowButtonStyle(pointsUp: pointsUp, isDisabled: isDisabled))
        .disabled(isDisabled)
        .accessibilityLabel(pointsUp ? "Increment" : "Decrement")
    }
}

private struct SpinArrowButtonStyle: ButtonStyle {
    var pointsUp: Bool
    var isDisabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        SpinArrowButtonBody(
            pointsUp: pointsUp,
            isDisabled: isDisabled,
            isPressed: configuration.isPressed
        )
    }
}

private struct SpinArrowButtonBody: View {
    var pointsUp: Bool
    var isDisabled: Bool
    var isPressed: Bool

    @State private var isHovering = false

    var body: some View {
        GeometryReader { proxy in
            let width = min(proxy.size.width * 0.52, 9)
            let height = min(proxy.size.height * 0.56, 5)
            ZStack {
                Rectangle()
                    .fill(backgroundColor)

                SpinTriangleShape(pointsUp: pointsUp)
                    .fill(fillColor)
                    .overlay {
                        SpinTriangleShape(pointsUp: pointsUp)
                            .stroke(strokeColor, lineWidth: 0.8)
                    }
                    .frame(width: width, height: height)
                    .offset(x: isPressed ? 0.5 : 0, y: isPressed ? 0.5 : 0)
            }
        }
        .contentShape(Rectangle())
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private var backgroundColor: Color {
        if isDisabled {
            return .ragnarokSurface
        }
        if isPressed {
            return Color(#colorLiteral(red: 0.7764705882, green: 0.8588235294, blue: 0.9882352941, alpha: 1))
        }
        if isHovering {
            return Color(#colorLiteral(red: 0.8549019608, green: 0.9137254902, blue: 0.9960784314, alpha: 1))
        }
        return .ragnarokSurface
    }

    private var fillColor: Color {
        if isDisabled {
            return Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1))
        }
        return (isHovering || isPressed)
            ? Color(#colorLiteral(red: 0.5607843137, green: 0.7254901961, blue: 0.9803921569, alpha: 1))
            : Color(#colorLiteral(red: 0.4549019608, green: 0.631372549, blue: 0.9294117647, alpha: 1))
    }

    private var strokeColor: Color {
        if isDisabled {
            return Color(#colorLiteral(red: 0.5882352941, green: 0.5882352941, blue: 0.5882352941, alpha: 1))
        }
        return Color(#colorLiteral(red: 0.2549019608, green: 0.3921568627, blue: 0.6901960784, alpha: 1))
    }
}

private struct SpinTriangleShape: Shape {
    var pointsUp: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if pointsUp {
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        } else {
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}
