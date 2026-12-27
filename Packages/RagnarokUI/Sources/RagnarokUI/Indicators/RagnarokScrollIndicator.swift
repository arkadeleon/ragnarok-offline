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
            let travel = availableLength - thumbLength
            let thumbY = thumbEndInset + travel * clampedProgress

            ZStack(alignment: .top) {
                TrackSurface(style: .rail, axis: .vertical)

                // Ice-blue cylindrical capsule thumb (scroll0bar_up/mid/down.bmp)
                CapsuleSurface(
                    tone: isEnabled ? .blue : .disabled,
                    style: .thumb,
                    axis: .vertical
                )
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
            let travel = availableLength - thumbLength
            let thumbX = thumbEndInset + travel * clampedProgress

            ZStack(alignment: .leading) {
                TrackSurface(style: .rail, axis: .horizontal)

                // Ice-blue glass capsule thumb (scroll1bar_left/mid/right.bmp)
                CapsuleSurface(
                    tone: isEnabled ? .blue : .disabled,
                    style: .thumb,
                    axis: .horizontal
                )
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
