//
//  RagnarokSlider.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic Ragnarok Online horizontal slider modeled after `CUIHScrollBar`
/// (`scroll1left.bmp` + `scroll1mid.bmp` + `scroll1bar_left/mid/right.bmp` + `scroll1right.bmp`).
public struct RagnarokSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double>
    var step: Double?
    var onEditingChanged: (Bool) -> Void

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isDragging = false

    public var body: some View {
        HStack(spacing: 0) {
            RagnarokSliderArrowButton(direction: .left, size: metrics.sliderArrowSize) {
                stepValue(by: -arrowIncrement)
            }

            GeometryReader { proxy in
                let thumbWidth = metrics.sliderThumbWidth
                let thumbHeight = metrics.sliderThumbHeight
                let travel = max(proxy.size.width - thumbWidth, 1)
                let thumbX = travel * fraction

                ZStack(alignment: .leading) {
                    TrackSurface(style: .rail, axis: .horizontal)
                        .frame(height: metrics.sliderTrackHeight)

                    // Ice-blue glass capsule thumb (scroll1bar_left/mid/right.bmp)
                    CapsuleSurface(
                        tone: isEnabled ? .blue : .disabled,
                        style: .thumb,
                        axis: .horizontal,
                        isHighlighted: isDragging
                    )
                    .frame(width: thumbWidth, height: thumbHeight)
                    .offset(x: thumbX)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            guard isEnabled else {
                                return
                            }
                            if !isDragging {
                                isDragging = true
                                onEditingChanged(true)
                            }
                            let rawFraction = min(max((gesture.location.x - thumbWidth / 2) / travel, 0), 1)
                            updateValue(forFraction: rawFraction)
                        }
                        .onEnded { _ in
                            guard isDragging else {
                                return
                            }
                            isDragging = false
                            onEditingChanged(false)
                        }
                )
            }

            RagnarokSliderArrowButton(direction: .right, size: metrics.sliderArrowSize) {
                stepValue(by: arrowIncrement)
            }
        }
        .frame(height: controlHeight)
        .accessibilityElement()
        .accessibilityValue("\(Int(fraction * 100))%")
        .accessibilityAdjustableAction { direction in
            guard isEnabled else {
                return
            }
            let increment = step ?? ((range.upperBound - range.lowerBound) / 10)
            switch direction {
            case .increment:
                value = min(value + increment, range.upperBound)
            case .decrement:
                value = max(value - increment, range.lowerBound)
            @unknown default:
                break
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var fraction: Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else {
            return 0
        }
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    private var arrowIncrement: Double {
        if let step, step > 0 {
            return step
        }
        return (range.upperBound - range.lowerBound) / 20
    }

    private var controlHeight: CGFloat {
        metrics.sliderArrowSize
    }

    public init(
        value: Binding<Double>,
        in range: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self._value = value
        self.range = range
        self.step = step
        self.onEditingChanged = onEditingChanged
    }

    private func updateValue(forFraction fraction: Double) {
        let span = range.upperBound - range.lowerBound
        var candidate = range.lowerBound + span * fraction
        if let step, step > 0 {
            let steps = ((candidate - range.lowerBound) / step).rounded()
            candidate = range.lowerBound + steps * step
        }
        value = min(max(candidate, range.lowerBound), range.upperBound)
    }

    private func stepValue(by delta: Double) {
        guard isEnabled else {
            return
        }
        onEditingChanged(true)
        var candidate = value + delta
        if let step, step > 0 {
            let steps = ((candidate - range.lowerBound) / step).rounded()
            candidate = range.lowerBound + steps * step
        }
        value = min(max(candidate, range.lowerBound), range.upperBound)
        onEditingChanged(false)
    }
}

/// Classic `scroll1left.bmp` / `scroll1right.bmp` ice-blue crystal arrow button.
private struct RagnarokSliderArrowButton: View {
    enum Direction {
        case left
        case right
    }

    var direction: Direction
    var size: CGFloat
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            EmptyView()
        }
        .buttonStyle(RagnarokSliderArrowButtonStyle(direction: direction, size: size))
    }
}

private struct RagnarokSliderArrowButtonStyle: ButtonStyle {
    var direction: RagnarokSliderArrowButton.Direction
    var size: CGFloat

    @Environment(\.isEnabled) private var isEnabled

    private var arrowWidth: CGFloat {
        (size * 0.77).rounded()
    }

    private var strokeStops: [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.56, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.48, green: 0.48, blue: 0.48, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.2901960784, green: 0.4117647059, blue: 0.7647058824, alpha: 1)), location: 0.00), // #4A69C3
            .init(color: Color(#colorLiteral(red: 0.1843137255, green: 0.2784313725, blue: 0.5529411765, alpha: 1)), location: 1.00), // #2F478D
        ]
    }

    func makeBody(configuration: Configuration) -> some View {
        let shape = SliderArrowShape(direction: direction)
        shape
            .fill(
                LinearGradient(
                    stops: fillStops(isPressed: configuration.isPressed),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                shape.stroke(
                    LinearGradient(
                        stops: strokeStops,
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(
                        lineWidth: RagnarokMetrics.borderWidth,
                        lineJoin: .round
                    )
                )
            }
            .frame(width: arrowWidth, height: size)
            .offset(y: configuration.isPressed ? 0.5 : 0)
            .frame(minWidth: arrowWidth, maxHeight: .infinity)
            .contentShape(Rectangle())
    }

    private func fillStops(isPressed: Bool) -> [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.86, green: 0.86, blue: 0.86, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.72, green: 0.72, blue: 0.72, alpha: 1)), location: 1.00),
            ]
        }
        if isPressed {
            return [
                .init(color: Color(#colorLiteral(red: 0.5607843137, green: 0.6431372549, blue: 0.862745098, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.8117647059, green: 0.8431372549, blue: 0.937254902, alpha: 1)), location: 1.00), // #CFD7EF
            ]
        }
        // scroll1left.bmp / scroll1right.bmp: #DFE7F6 -> #CFD7EF -> #9CADDE -> #889ED8
        return [
            .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9058823529, blue: 0.9647058824, alpha: 1)), location: 0.00), // #DFE7F6
            .init(color: Color(#colorLiteral(red: 0.8117647059, green: 0.8431372549, blue: 0.937254902, alpha: 1)), location: 0.40), // #CFD7EF
            .init(color: Color(#colorLiteral(red: 0.6117647059, green: 0.6784313725, blue: 0.8705882353, alpha: 1)), location: 0.78), // #9CADDE
            .init(color: Color(#colorLiteral(red: 0.5254901961, green: 0.6117647059, blue: 0.8470588235, alpha: 1)), location: 1.00), // #869CD8
        ]
    }
}

/// Crystal home-plate pentagon arrow matching `scroll1left.bmp` and `scroll1right.bmp`
/// (10x13 proportions: 45-degree pointed tip + flat horizontal top/bottom shoulders + flush vertical base).
private struct SliderArrowShape: Shape {
    var direction: RagnarokSliderArrowButton.Direction

    func path(in rect: CGRect) -> Path {
        let strokeHalf: CGFloat = 0.5
        let minX = rect.minX + strokeHalf
        let maxX = rect.maxX - strokeHalf
        let minY = rect.minY + strokeHalf
        let maxY = rect.maxY - strokeHalf
        let midY = rect.midY
        let bevel = min((maxY - minY) * 0.5, max((maxX - minX) * 0.67, 1))

        var path = Path()
        switch direction {
        case .left:
            let shoulderX = minX + bevel
            path.move(to: CGPoint(x: maxX, y: minY))
            path.addLine(to: CGPoint(x: shoulderX, y: minY))
            path.addLine(to: CGPoint(x: minX, y: midY))
            path.addLine(to: CGPoint(x: shoulderX, y: maxY))
            path.addLine(to: CGPoint(x: maxX, y: maxY))
            path.closeSubpath()
        case .right:
            let shoulderX = maxX - bevel
            path.move(to: CGPoint(x: minX, y: minY))
            path.addLine(to: CGPoint(x: shoulderX, y: minY))
            path.addLine(to: CGPoint(x: maxX, y: midY))
            path.addLine(to: CGPoint(x: shoulderX, y: maxY))
            path.addLine(to: CGPoint(x: minX, y: maxY))
            path.closeSubpath()
        }
        return path
    }
}
