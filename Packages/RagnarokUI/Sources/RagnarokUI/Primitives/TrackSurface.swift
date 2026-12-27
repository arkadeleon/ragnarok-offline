//
//  TrackSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/26.
//

import SwiftUI

/// Classic Ragnarok Online recessed track surface (`gze_bg_*` capsule trough / `scroll0mid` & `scroll1mid` open rail).
struct TrackSurface: View {
    enum Style: String, CaseIterable, Sendable, Hashable {
        /// Enclosed silver-to-white concave capsule trough (`gze_bg_*`).
        case capsule
        /// Open-ended cool-gray recessed rail (`scroll0mid` / `scroll1mid`).
        case rail
    }

    var style: Style = .capsule
    var axis: Axis = .horizontal

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        switch style {
        case .capsule:
            capsuleBody
        case .rail:
            railBody
        }
    }

    private var capsuleBody: some View {
        GeometryReader { proxy in
            let thickness = axis == .horizontal ? proxy.size.height : proxy.size.width
            // Fixed-width end bevel matching gze_bg_right.bmp (4px on 9px height)
            let endShadowLength = thickness * 0.44

            Capsule()
                .fill(
                    LinearGradient(
                        stops: capsuleFillStops,
                        startPoint: axis == .horizontal ? .top : .leading,
                        endPoint: axis == .horizontal ? .bottom : .trailing
                    )
                )
                .overlay {
                    capsuleEndShadow(length: endShadowLength)
                        .clipShape(Capsule())
                }
                .overlay {
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                stops: capsuleBorderStops,
                                startPoint: axis == .horizontal ? .top : .leading,
                                endPoint: axis == .horizontal ? .bottom : .trailing
                            ),
                            lineWidth: RagnarokMetrics.borderWidth
                        )
                }
        }
    }

    private var railBody: some View {
        Rectangle()
            .fill(railFillColor)
            .overlay(alignment: axis == .horizontal ? .top : .leading) {
                railBorderColor
                    .frame(
                        width: axis == .vertical ? RagnarokMetrics.borderWidth : nil,
                        height: axis == .horizontal ? RagnarokMetrics.borderWidth : nil
                    )
            }
            .overlay(alignment: axis == .horizontal ? .bottom : .trailing) {
                railBorderColor
                    .frame(
                        width: axis == .vertical ? RagnarokMetrics.borderWidth : nil,
                        height: axis == .horizontal ? RagnarokMetrics.borderWidth : nil
                    )
            }
    }

    // gze_bg.bmp / basewin_bg.bmp recessed silver-to-white concave trough
    private var capsuleFillStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.74, green: 0.74, blue: 0.75, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.88, green: 0.88, blue: 0.89, alpha: 1)), location: 0.55),
                .init(color: Color(#colorLiteral(red: 0.94, green: 0.94, blue: 0.94, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.6431372549, alpha: 1)), location: 0.00), // #A0A0A4
            .init(color: Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)), location: 0.24), // #C0C0C0
            .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.8745098039, blue: 0.8823529412, alpha: 1)), location: 0.50),
            .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.9803921569, blue: 0.9843137255, alpha: 1)), location: 0.76),
            .init(color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)), location: 0.90), // #FFFFFF
            .init(color: Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1)), location: 1.00),
        ]
    }

    private var capsuleBorderStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.58, green: 0.58, blue: 0.60, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.76, green: 0.76, blue: 0.76, alpha: 1)), location: 1.00),
            ]
        }
        return [
            .init(color: Color(#colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.5019607843, alpha: 1)), location: 0.00), // #606080
            .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.58, alpha: 1)), location: 0.35),
            .init(color: Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)), location: 1.00), // #C0C0C0
        ]
    }

    // gze_bg_right.bmp fixed-width inner bevel shadow (#404040 -> #606080 -> clear)
    private var capsuleEndShadowColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.2509803922, green: 0.2509803922, blue: 0.2509803922, alpha: 0.72)) // #404040
            : Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.35))
    }

    private var capsuleEndMidShadowColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.5019607843, alpha: 0.32)) // #606080
            : Color(#colorLiteral(red: 0.55, green: 0.55, blue: 0.55, alpha: 0.16))
    }

    // scroll0mid.bmp / scroll1mid.bmp cool-gray recessed rail
    private var railFillColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.8431372549, green: 0.8588235294, blue: 0.8745098039, alpha: 1)) // #D7DBDF
            : Color(#colorLiteral(red: 0.8862745098, green: 0.8862745098, blue: 0.8862745098, alpha: 1))
    }

    private var railBorderColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.7450980392, green: 0.7647058824, blue: 0.7843137255, alpha: 1)) // #BEC3C8
            : Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1))
    }

    @ViewBuilder
    private func capsuleEndShadow(length: CGFloat) -> some View {
        switch axis {
        case .horizontal:
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(
                    colors: [.clear, capsuleEndMidShadowColor, capsuleEndShadowColor],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: length)
            }
        case .vertical:
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                LinearGradient(
                    colors: [.clear, capsuleEndMidShadowColor, capsuleEndShadowColor],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: length)
            }
        }
    }
}
