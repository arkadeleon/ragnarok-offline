//
//  CapsuleBarView.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic `gze_bg_*` + `gzeblue_*` / `gzered_*` recessed capsule bar with deep curved end-caps.
struct CapsuleBarView: View {
    var value: Double
    var tone: RagnarokGaugeStyle.Tone
    var isEnabled: Bool
    var height: CGFloat

    var body: some View {
        GeometryReader { proxy in
            // Original gzeblue/gzered is 8px tall sitting flush at the top of the 9px gze_bg trough
            let fillHeight = height - RagnarokMetrics.borderWidth
            let totalWidth = proxy.size.width
            let fillWidth = value > 0 ? min(max(totalWidth * value, fillHeight), totalWidth) : 0

            ZStack(alignment: .topLeading) {
                TrackSurface(style: .capsule, axis: .horizontal)

                if fillWidth > 0 {
                    CapsuleSurface(tone: capsuleTone, style: .bar)
                        .frame(width: fillWidth, height: fillHeight)
                }
            }
        }
        .frame(idealWidth: 160)
        .frame(height: height)
    }

    private var capsuleTone: CapsuleSurface.Tone {
        guard isEnabled else {
            return .disabled
        }
        switch tone {
        case .blue:
            return .blue
        case .red:
            return .red
        case .green:
            return .green
        }
    }
}

/// Indeterminate Aqua-style barber-pole diagonal stripes scrolling across the classic ice-blue gel capsule.
struct BarberPoleCapsuleBarView: View {
    var isEnabled: Bool
    var height: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let fillHeight = height - RagnarokMetrics.borderWidth

        CapsuleBarView(
            value: 1,
            tone: .blue,
            isEnabled: isEnabled,
            height: height
        )
        .overlay(alignment: .top) {
            TimelineView(.animation(paused: reduceMotion || !isEnabled)) { timeline in
                let phase = (reduceMotion || !isEnabled)
                    ? 0
                    : (timeline.date.timeIntervalSinceReferenceDate * 1.15).truncatingRemainder(dividingBy: 1)

                Canvas { context, size in
                    let period = size.height * 1.6
                    let stripeWidth = period * 0.46
                    let skew = size.height * 0.78
                    let offset = phase * period

                    var x = -period - skew + offset
                    while x < size.width + skew {
                        var stripe = Path()
                        stripe.move(to: CGPoint(x: x + skew, y: 0))
                        stripe.addLine(to: CGPoint(x: x + skew + stripeWidth, y: 0))
                        stripe.addLine(to: CGPoint(x: x + stripeWidth, y: size.height))
                        stripe.addLine(to: CGPoint(x: x, y: size.height))
                        stripe.closeSubpath()

                        context.fill(stripe, with: .color(stripeTintColor))

                        var sheen = Path()
                        sheen.move(to: CGPoint(x: x + skew + stripeWidth, y: 0))
                        sheen.addLine(to: CGPoint(x: x + skew + stripeWidth + 1.5, y: 0))
                        sheen.addLine(to: CGPoint(x: x + stripeWidth + 1.5, y: size.height))
                        sheen.addLine(to: CGPoint(x: x + stripeWidth, y: size.height))
                        sheen.closeSubpath()

                        context.fill(sheen, with: .color(stripeHighlightColor))

                        x += period
                    }
                }
            }
            .clipShape(Capsule())
            .padding(0.75)
            .frame(height: fillHeight)
        }
    }

    private var stripeTintColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 0.2117647059, green: 0.3294117647, blue: 0.6509803922, alpha: 0.26)) // #3654A6
            : Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.16))
    }

    private var stripeHighlightColor: Color {
        isEnabled
            ? Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.34))
            : Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.2))
    }
}
