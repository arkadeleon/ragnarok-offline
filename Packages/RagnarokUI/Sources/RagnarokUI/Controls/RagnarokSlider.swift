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
    @State private var isHoveringTrack = false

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
                    // Recessed cool-gray track (scroll1mid.bmp)
                    Rectangle()
                        .fill(trackFillColor)
                        .frame(height: metrics.sliderTrackHeight)
                        .overlay(alignment: .top) {
                            VStack(spacing: 0) {
                                trackTopBorderColor
                                    .frame(height: RagnarokMetrics.borderWidth)
                                trackInnerShadowColor
                                    .frame(height: RagnarokMetrics.borderWidth)
                            }
                        }
                        .overlay(alignment: .bottom) {
                            trackBottomBorderColor
                                .frame(height: RagnarokMetrics.borderWidth)
                        }

                    // Ice-blue glass capsule thumb (scroll1bar_left/mid/right.bmp)
                    Capsule()
                        .fill(
                            LinearGradient(
                                stops: thumbStops,
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        stops: thumbEndcapShadingStops,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        }
                        .overlay {
                            Capsule()
                                .strokeBorder(
                                    LinearGradient(
                                        stops: thumbBorderStops,
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: RagnarokMetrics.borderWidth
                                )
                        }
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
                .onHover { hovering in
                    isHoveringTrack = hovering
                }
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

    // scroll1mid.bmp recessed cool-gray track colors
    private var trackFillColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.8431372549, green: 0.8588235294, blue: 0.8745098039, alpha: 1)) // #D7DBDF
            : Color(#colorLiteral(red: 0.8862745098, green: 0.8862745098, blue: 0.8862745098, alpha: 1))
    }

    private var trackTopBorderColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.368627451, green: 0.3725490196, blue: 0.3803921569, alpha: 1)) // #5E5F61
            : Color(#colorLiteral(red: 0.62, green: 0.62, blue: 0.62, alpha: 1))
    }

    private var trackInnerShadowColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.6823529412, green: 0.6941176471, blue: 0.7058823529, alpha: 1)) // #AEB1B4
            : Color(#colorLiteral(red: 0.78, green: 0.78, blue: 0.78, alpha: 1))
    }

    private var trackBottomBorderColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.7450980392, green: 0.7647058824, blue: 0.7843137255, alpha: 1)) // #BEC3C8
            : Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1))
    }

    // scroll1bar_mid.bmp vertical ice-blue glass capsule stops
    private var thumbStops: [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.78, green: 0.78, blue: 0.78, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.45),
                .init(color: Color(#colorLiteral(red: 0.88, green: 0.88, blue: 0.88, alpha: 1)), location: 0.88),
                .init(color: Color(#colorLiteral(red: 0.76, green: 0.76, blue: 0.76, alpha: 1)), location: 1.00),
            ]
        }
        if isDragging || isHoveringTrack {
            return [
                .init(color: Color(#colorLiteral(red: 0.7254901961, green: 0.8039215686, blue: 0.9607843137, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.568627451, green: 0.6901960784, blue: 0.9254901961, alpha: 1)), location: 0.42),
                .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9568627451, blue: 1, alpha: 1)), location: 0.84),
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.7882352941, blue: 0.9803921569, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.6823529412, green: 0.7450980392, blue: 0.8823529412, alpha: 1)), location: 0.00), // #AEBEE1
            .init(color: Color(#colorLiteral(red: 0.7058823529, green: 0.768627451, blue: 0.9098039216, alpha: 1)), location: 0.16), // #B4C4E8
            .init(color: Color(#colorLiteral(red: 0.5294117647, green: 0.6470588235, blue: 0.8784313725, alpha: 1)), location: 0.42), // #87A5E0
            .init(color: Color(#colorLiteral(red: 0.6823529412, green: 0.7764705882, blue: 0.9803921569, alpha: 1)), location: 0.68), // #AEC6FA
            .init(color: Color(#colorLiteral(red: 0.8039215686, green: 0.9254901961, blue: 1, alpha: 1)), location: 0.86), // #CDECFF
            .init(color: Color(#colorLiteral(red: 0.6470588235, green: 0.7411764706, blue: 0.9607843137, alpha: 1)), location: 1.00), // #A5BDF5
        ]
    }

    // scroll1bar_left.bmp / scroll1bar_right.bmp deep royal-blue curved end-cap shading
    private var thumbEndcapShadingStops: [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.45)), location: 0.00),
                .init(color: Color.clear, location: 0.28),
                .init(color: Color.clear, location: 0.72),
                .init(color: Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.45)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 0.88)), location: 0.00), // #283B93
            .init(color: Color(#colorLiteral(red: 0.3215686275, green: 0.4588235294, blue: 0.7725490196, alpha: 0.55)), location: 0.18), // #5275C5
            .init(color: Color.clear, location: 0.34),
            .init(color: Color.clear, location: 0.66),
            .init(color: Color(#colorLiteral(red: 0.3215686275, green: 0.4588235294, blue: 0.7725490196, alpha: 0.55)), location: 0.82), // #5275C5
            .init(color: Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 0.88)), location: 1.00), // #283B93
        ]
    }

    private var thumbBorderStops: [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.52, green: 0.52, blue: 0.52, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.58, green: 0.58, blue: 0.58, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 1)), location: 0.00), // #283B93
            .init(color: Color(#colorLiteral(red: 0.2117647059, green: 0.3294117647, blue: 0.6509803922, alpha: 1)), location: 0.50), // #3654A6
            .init(color: Color(#colorLiteral(red: 0.2862745098, green: 0.3960784314, blue: 0.6156862745, alpha: 1)), location: 1.00), // #49659D
        ]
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

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            EmptyView()
        }
        .buttonStyle(RagnarokSliderArrowButtonStyle(direction: direction, size: size, isHovering: isHovering))
        .onHover { hovering in
            isHovering = hovering
        }
    }
}

private struct RagnarokSliderArrowButtonStyle: ButtonStyle {
    var direction: RagnarokSliderArrowButton.Direction
    var size: CGFloat
    var isHovering: Bool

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
        if isHovering {
            return [
                .init(color: Color(#colorLiteral(red: 0.9215686275, green: 0.9529411765, blue: 0.9960784314, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.7254901961, green: 0.7960784314, blue: 0.9411764706, alpha: 1)), location: 0.50),
                .init(color: Color(#colorLiteral(red: 0.5882352941, green: 0.6745098039, blue: 0.8901960784, alpha: 1)), location: 1.00),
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
