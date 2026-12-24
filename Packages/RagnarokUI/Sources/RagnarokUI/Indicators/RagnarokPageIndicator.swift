//
//  RagnarokPageIndicator.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online dot page indicator (`page_ball_empty.bmp`, `page_ball_fill.bmp`).
///
/// `currentPage` is zero-based (`0..<pageCount`).
public struct RagnarokPageIndicator: View {
    @Binding private var currentPage: Int
    private var pageCount: Int
    private var isInteractive: Bool

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        HStack(spacing: dotSpacing) {
            ForEach(0..<pageCount, id: \.self) { index in
                if isInteractive {
                    Button {
                        currentPage = index
                    } label: {
                        RagnarokPageIndicatorDot(
                            isSelected: index == currentPage,
                            size: metrics.pageIndicatorDotSize
                        )
                        .padding(.vertical, metrics.isLarge ? 6 : 3)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Page \(index + 1)")
                    .accessibilityAddTraits(index == currentPage ? .isSelected : [])
                } else {
                    RagnarokPageIndicatorDot(
                        isSelected: index == currentPage,
                        size: metrics.pageIndicatorDotSize
                    )
                }
            }
        }
        .accessibilityElement(children: isInteractive ? .contain : .ignore)
        .accessibilityLabel(isInteractive ? "Page Indicator" : "Page \(currentPage + 1) of \(pageCount)")
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var dotSpacing: CGFloat {
        metrics.isLarge ? 8 : 6
    }

    public init(currentPage: Binding<Int>, pageCount: Int) {
        self._currentPage = currentPage
        self.pageCount = pageCount
        self.isInteractive = true
    }

    public init(currentPage: Int, pageCount: Int) {
        self._currentPage = .constant(currentPage)
        self.pageCount = pageCount
        self.isInteractive = false
    }
}

// MARK: - Internal Implementation

private struct RagnarokPageIndicatorDot: View {
    var isSelected: Bool
    var size: CGFloat

    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    stops: fillStops,
                    center: .center,
                    startRadius: 0,
                    endRadius: size * 0.55
                )
            )
            .overlay {
                Circle()
                    .strokeBorder(borderColor, lineWidth: borderWidth)
            }
            .frame(width: size, height: size)
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var borderWidth: CGFloat {
        isSelected ? RagnarokMetrics.borderWidth : 0.5
    }

    private var fillStops: [Gradient.Stop] {
        guard isEnabled else {
            if isSelected {
                return [
                    .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.0),
                    .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.56, alpha: 1)), location: 1.0),
                ]
            }
            return [
                .init(color: Color(#colorLiteral(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)), location: 0.0),
                .init(color: Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1)), location: 1.0),
            ]
        }

        if isSelected {
            // page_ball_fill.bmp: #7B94CE center -> #728BC8 mid -> #627BBE edge
            return [
                .init(color: Color(#colorLiteral(red: 0.4823529412, green: 0.5803921569, blue: 0.8078431373, alpha: 1)), location: 0.0), // #7B94CE
                .init(color: Color(#colorLiteral(red: 0.4470588235, green: 0.5450980392, blue: 0.7843137255, alpha: 1)), location: 0.55), // #728BC8
                .init(color: Color(#colorLiteral(red: 0.3843137255, green: 0.4823529412, blue: 0.7450980392, alpha: 1)), location: 1.0), // #627BBE
            ]
        }

        if isHovering {
            return [
                .init(color: Color(#colorLiteral(red: 0.6705882353, green: 0.7333333333, blue: 0.8862745098, alpha: 1)), location: 0.0),
                .init(color: Color(#colorLiteral(red: 0.5764705882, green: 0.6509803922, blue: 0.8352941176, alpha: 1)), location: 1.0),
            ]
        }

        // page_ball_empty.bmp: #C5CEE7 soft periwinkle-silver
        return [
            .init(color: Color(#colorLiteral(red: 0.7725490196, green: 0.8078431373, blue: 0.9058823529, alpha: 1)), location: 0.0), // #C5CEE7
            .init(color: Color(#colorLiteral(red: 0.8, green: 0.831372549, blue: 0.9176470588, alpha: 1)), location: 1.0), // #CCD4EA
        ]
    }

    private var borderColor: Color {
        guard isEnabled else {
            return isSelected
                ? Color(#colorLiteral(red: 0.50, green: 0.50, blue: 0.50, alpha: 1))
                : Color(#colorLiteral(red: 0.74, green: 0.74, blue: 0.74, alpha: 1))
        }

        if isSelected {
            return Color(#colorLiteral(red: 0.3843137255, green: 0.4823529412, blue: 0.7450980392, alpha: 1)) // #627BBE
        }

        if isHovering {
            return Color(#colorLiteral(red: 0.4705882353, green: 0.5490196078, blue: 0.7529411765, alpha: 1))
        }

        return Color(#colorLiteral(red: 0.72, green: 0.76, blue: 0.86, alpha: 0.85))
    }
}
