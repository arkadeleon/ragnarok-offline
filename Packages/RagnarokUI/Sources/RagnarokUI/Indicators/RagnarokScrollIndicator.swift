//
//  RagnarokScrollIndicator.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online 13pt recessed scroll indicator (`scroll0*` vertical / `scroll1*` horizontal).
public struct RagnarokScrollIndicator: View {
    private var axis: Axis
    private var progress: Double
    private var visibleRatio: Double

    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        switch axis {
        case .vertical:
            verticalBody
                .frame(width: RagnarokMetrics.scrollbarThickness)
        case .horizontal:
            horizontalBody
                .frame(height: RagnarokMetrics.scrollbarThickness)
        }
    }

    private var verticalBody: some View {
        GeometryReader { proxy in
            let availableLength = proxy.size.height - thumbEndInset * 2
            let thumbLength = min(max(availableLength * clampedVisibleRatio, minThumbLength), availableLength)
            let capLength = min(thumbThickness * 0.55, thumbLength * 0.5)
            let travel = availableLength - thumbLength
            let thumbY = thumbEndInset + travel * clampedProgress

            ZStack(alignment: .top) {
                // Full-width recessed vertical track flush to the trailing edge
                Rectangle()
                    .fill(trackFillColor)
                    .overlay(alignment: .leading) {
                        trackBorderColor
                            .frame(width: RagnarokMetrics.borderWidth)
                    }
                    .overlay(alignment: .trailing) {
                        trackBorderColor
                            .frame(width: RagnarokMetrics.borderWidth)
                    }

                // Ice-blue cylindrical capsule thumb (scroll0bar_up/mid/down.bmp)
                Capsule()
                    .fill(
                        LinearGradient(
                            stops: verticalThumbStops,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay {
                        VStack(spacing: 0) {
                            LinearGradient(
                                colors: [endcapDeepColor, endcapMidColor, .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: capLength)

                            Spacer(minLength: 0)

                            LinearGradient(
                                colors: [.clear, bottomGlowColor],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: capLength)
                        }
                        .clipShape(Capsule())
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
                    .frame(width: thumbThickness, height: thumbLength)
                    .offset(y: thumbY)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var horizontalBody: some View {
        GeometryReader { proxy in
            let availableLength = proxy.size.width - thumbEndInset * 2
            let thumbLength = min(max(availableLength * clampedVisibleRatio, minThumbLength), availableLength)
            let capLength = min(thumbThickness * 0.55, thumbLength * 0.5)
            let travel = availableLength - thumbLength
            let thumbX = thumbEndInset + travel * clampedProgress

            ZStack(alignment: .leading) {
                // Full-height recessed horizontal track flush to the bottom edge
                Rectangle()
                    .fill(trackFillColor)
                    .overlay(alignment: .top) {
                        trackBorderColor
                            .frame(height: RagnarokMetrics.borderWidth)
                    }
                    .overlay(alignment: .bottom) {
                        trackBorderColor
                            .frame(height: RagnarokMetrics.borderWidth)
                    }

                // Ice-blue glass capsule thumb (scroll1bar_left/mid/right.bmp)
                Capsule()
                    .fill(
                        LinearGradient(
                            stops: horizontalThumbStops,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        HStack(spacing: 0) {
                            LinearGradient(
                                colors: [endcapDeepColor, endcapMidColor, .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: capLength)

                            Spacer(minLength: 0)

                            LinearGradient(
                                colors: [.clear, endcapMidColor, endcapDeepColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: capLength)
                        }
                        .clipShape(Capsule())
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
                    .frame(width: thumbLength, height: thumbThickness)
                    .offset(x: thumbX)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var thumbThickness: CGFloat {
        RagnarokMetrics.scrollbarThickness - RagnarokMetrics.borderWidth * 2
    }

    private var thumbEndInset: CGFloat {
        2
    }

    private var minThumbLength: CGFloat {
        20
    }

    private var clampedProgress: Double {
        min(max(progress, 0), 1)
    }

    private var clampedVisibleRatio: Double {
        min(max(visibleRatio, 0), 1)
    }

    // scroll0mid.bmp / scroll1mid.bmp recessed cool-gray track colors
    private var trackFillColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.8431372549, green: 0.8588235294, blue: 0.8745098039, alpha: 1)) // #D7DBDF
            : Color(#colorLiteral(red: 0.8862745098, green: 0.8862745098, blue: 0.8862745098, alpha: 1))
    }

    private var trackBorderColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.7450980392, green: 0.7647058824, blue: 0.7843137255, alpha: 1)) // #BEC3C8
            : Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1))
    }

    // scroll0bar_mid.bmp cylindrical vertical thumb shading (#6F8DD0 -> #7F9DDE -> #95B0E8)
    private var verticalThumbStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.84, green: 0.84, blue: 0.84, alpha: 1)), location: 0.50),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.4352941176, green: 0.5529411765, blue: 0.8156862745, alpha: 1)), location: 0.00), // #6F8DD0
            .init(color: Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)), location: 0.22), // #7F9DDE
            .init(color: Color(#colorLiteral(red: 0.5843137255, green: 0.6901960784, blue: 0.9098039216, alpha: 1)), location: 0.50), // #95B0E8
            .init(color: Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)), location: 0.78), // #7F9DDE
            .init(color: Color(#colorLiteral(red: 0.4352941176, green: 0.5529411765, blue: 0.8156862745, alpha: 1)), location: 1.00), // #6F8DD0
        ]
    }

    // scroll1bar_mid.bmp horizontal glass capsule shading
    private var horizontalThumbStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.78, green: 0.78, blue: 0.78, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.45),
                .init(color: Color(#colorLiteral(red: 0.88, green: 0.88, blue: 0.88, alpha: 1)), location: 0.88),
                .init(color: Color(#colorLiteral(red: 0.76, green: 0.76, blue: 0.76, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.6823529412, green: 0.7450980392, blue: 0.8823529412, alpha: 1)), location: 0.00), // #AEBEE1
            .init(color: Color(#colorLiteral(red: 0.5294117647, green: 0.6470588235, blue: 0.8784313725, alpha: 1)), location: 0.42), // #87A5E0
            .init(color: Color(#colorLiteral(red: 0.8039215686, green: 0.9254901961, blue: 1, alpha: 1)), location: 0.86), // #CDECFF
            .init(color: Color(#colorLiteral(red: 0.6470588235, green: 0.7411764706, blue: 0.9607843137, alpha: 1)), location: 1.00), // #A5BDF5
        ]
    }

    // Fixed-length curved endcap shading (scroll0bar_up/down.bmp & scroll1bar_left/right.bmp)
    private var endcapDeepColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 0.85)) // #283B93
            : Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.45))
    }

    private var endcapMidColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.3215686275, green: 0.4588235294, blue: 0.7725490196, alpha: 0.50)) // #5275C5
            : Color(#colorLiteral(red: 0.55, green: 0.55, blue: 0.55, alpha: 0.25))
    }

    private var bottomGlowColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.8039215686, green: 0.9254901961, blue: 1, alpha: 0.78)) // #CDECFF
            : Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.25))
    }

    private var thumbBorderStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.52, green: 0.52, blue: 0.52, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.58, green: 0.58, blue: 0.58, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.2117647059, green: 0.3294117647, blue: 0.6509803922, alpha: 1)), location: 0.00), // #3654A6
            .init(color: Color(#colorLiteral(red: 0.2705882353, green: 0.4117647059, blue: 0.7254901961, alpha: 1)), location: 0.50), // #4569B9
            .init(color: Color(#colorLiteral(red: 0.2862745098, green: 0.3960784314, blue: 0.6156862745, alpha: 1)), location: 1.00), // #49659D
        ]
    }

    public init(
        axis: Axis = .vertical,
        progress: Double,
        visibleRatio: Double
    ) {
        self.axis = axis
        self.progress = progress
        self.visibleRatio = visibleRatio
    }
}

public extension View {
    /// Attaches a classic 13pt `RagnarokScrollIndicator` driven by `onScrollGeometryChange`,
    /// keeping native `ScrollView` scrolling gestures intact.
    func ragnarokScrollIndicator(
        _ axis: Axis = .vertical,
        hidesWhenFull: Bool = true
    ) -> some View {
        modifier(ScrollIndicatorModifier(axis: axis, hidesWhenFull: hidesWhenFull))
    }
}

// MARK: - Internal Implementation

private struct ScrollIndicatorMetrics: Equatable, Sendable {
    var progress: Double = 0
    var visibleRatio: Double = 1
}

private struct ScrollIndicatorModifier: ViewModifier {
    var axis: Axis
    var hidesWhenFull: Bool

    @State private var scrollMetrics = ScrollIndicatorMetrics()

    func body(content: Content) -> some View {
        let showsIndicator = !hidesWhenFull || scrollMetrics.visibleRatio < 0.999

        content
            .scrollIndicators(.hidden)
            .contentMargins(
                axis == .vertical ? .trailing : .bottom,
                showsIndicator ? RagnarokMetrics.scrollbarThickness : 0,
                for: .scrollContent
            )
            .onScrollGeometryChange(for: ScrollIndicatorMetrics.self) { geometry in
                let viewport: CGFloat
                let contentLength: CGFloat
                let offset: CGFloat

                switch axis {
                case .vertical:
                    viewport = geometry.containerSize.height
                    contentLength = geometry.contentSize.height
                    offset = geometry.contentOffset.y + geometry.contentInsets.top
                case .horizontal:
                    viewport = geometry.containerSize.width
                    contentLength = geometry.contentSize.width
                    offset = geometry.contentOffset.x + geometry.contentInsets.leading
                }

                guard contentLength > 0 else {
                    return ScrollIndicatorMetrics(progress: 0, visibleRatio: 1)
                }

                let scrollable = contentLength - viewport
                let progress = scrollable > 0 ? min(max(Double(offset / scrollable), 0), 1) : 0
                let visibleRatio = min(max(Double(viewport / contentLength), 0), 1)
                return ScrollIndicatorMetrics(progress: progress, visibleRatio: visibleRatio)
            } action: { _, newValue in
                scrollMetrics = newValue
            }
            .overlay(alignment: axis == .vertical ? .trailing : .bottom) {
                if showsIndicator {
                    RagnarokScrollIndicator(
                        axis: axis,
                        progress: scrollMetrics.progress,
                        visibleRatio: scrollMetrics.visibleRatio
                    )
                    .padding(axis == .vertical ? .vertical : .horizontal, RagnarokMetrics.borderWidth)
                    .allowsHitTesting(false)
                }
            }
    }
}
