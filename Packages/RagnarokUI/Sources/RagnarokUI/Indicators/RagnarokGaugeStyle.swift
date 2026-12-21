//
//  RagnarokGaugeStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online horizontal capsule gauge style (`gze_bg_*`, `gzeblue_*`, `gzered_*`).
public struct RagnarokGaugeStyle: GaugeStyle {
    public enum Tone: Sendable, Hashable {
        /// Classic ice-blue gel (`gzeblue`).
        case blue
        /// Classic rose-red gel (`gzered`).
        case red
        /// Classic mint-green gel.
        case green
    }

    var tone: Tone

    public init(tone: Tone = .blue) {
        self.tone = tone
    }

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokGaugeBody(configuration: configuration, tone: tone)
    }
}

extension GaugeStyle where Self == RagnarokGaugeStyle {
    /// Classic Ragnarok Online ice-blue capsule gauge style.
    public static var ragnarok: RagnarokGaugeStyle {
        RagnarokGaugeStyle(tone: .blue)
    }

    /// Classic Ragnarok Online capsule gauge style with an explicit tone.
    public static func ragnarok(tone: RagnarokGaugeStyle.Tone) -> RagnarokGaugeStyle {
        RagnarokGaugeStyle(tone: tone)
    }
}

// MARK: - Internal Implementation

private struct RagnarokGaugeBody: View {
    var configuration: GaugeStyleConfiguration
    var tone: RagnarokGaugeStyle.Tone

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                configuration.label
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextAccent : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .padding(.bottom, metrics.isLarge ? 4 : 2)

                Spacer(minLength: 0)

                configuration.currentValueLabel
                    .font(metrics.font.numeric)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .padding(.bottom, metrics.isLarge ? 4 : 2)
            }

            HStack(spacing: 6) {
                configuration.minimumValueLabel
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextSecondary : .ragnarokTextDisabled)

                CapsuleGaugeBarView(
                    value: clampedValue,
                    tone: tone,
                    isEnabled: isEnabled,
                    height: metrics.gaugeHeight
                )

                configuration.maximumValueLabel
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextSecondary : .ragnarokTextDisabled)
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var clampedValue: Double {
        min(max(configuration.value, 0), 1)
    }
}

/// Classic `gze_bg_*` + `gzeblue_*` / `gzered_*` recessed capsule gauge with deep curved end-caps.
private struct CapsuleGaugeBarView: View {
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
            let capWidth = min(fillHeight * 0.55, fillWidth * 0.5)
            // Fixed-width right-end bevel matching gze_bg_right.bmp (4px on 9px height)
            let rightShadowWidth = height * 0.44

            ZStack(alignment: .topLeading) {
                // Recessed capsule trough (gze_bg_left/mid/right.bmp)
                Capsule()
                    .fill(
                        LinearGradient(
                            stops: trackStops,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        HStack(spacing: 0) {
                            Spacer(minLength: 0)
                            LinearGradient(
                                colors: [.clear, trackRightMidShadowColor, trackRightShadowColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: rightShadowWidth)
                        }
                        .clipShape(Capsule())
                    }
                    .overlay {
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    stops: trackBorderStops,
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: RagnarokMetrics.borderWidth
                            )
                    }

                // Glossy gel capsule fill with deep curved end-caps (gzeblue/gzered_left/mid/right.bmp)
                if fillWidth > 0 {
                    Capsule()
                        .fill(
                            LinearGradient(
                                stops: fillStops,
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
                                .frame(width: capWidth)

                                Spacer(minLength: 0)

                                LinearGradient(
                                    colors: [.clear, endcapMidColor, endcapDeepColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                .frame(width: capWidth)
                            }
                            .clipShape(Capsule())
                        }
                        .overlay {
                            Capsule()
                                .strokeBorder(
                                    LinearGradient(
                                        stops: fillBorderStops,
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 0.75
                                )
                        }
                        .frame(width: fillWidth, height: fillHeight)
                }
            }
        }
        .frame(height: height)
    }

    // gze_bg.bmp / basewin_bg.bmp clean recessed silver-to-white concave trough
    private var trackStops: [Gradient.Stop] {
        [
            .init(color: Color(#colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.6431372549, alpha: 1)), location: 0.00), // #A0A0A4
            .init(color: Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)), location: 0.24), // #C0C0C0
            .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.8745098039, blue: 0.8823529412, alpha: 1)), location: 0.50),
            .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.9803921569, blue: 0.9843137255, alpha: 1)), location: 0.76),
            .init(color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)), location: 0.90), // #FFFFFF
            .init(color: Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1)), location: 1.00),
        ]
    }

    private var trackBorderStops: [Gradient.Stop] {
        [
            .init(color: Color(#colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.5019607843, alpha: 1)), location: 0.00), // #606080
            .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.58, alpha: 1)), location: 0.35),
            .init(color: Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)), location: 1.00), // #C0C0C0
        ]
    }

    // gze_bg_right.bmp fixed-width right-end inner bevel shadow (#404040 -> #606080 -> clear)
    private var trackRightShadowColor: Color {
        Color(#colorLiteral(red: 0.2509803922, green: 0.2509803922, blue: 0.2509803922, alpha: 0.72)) // #404040
    }

    private var trackRightMidShadowColor: Color {
        Color(#colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.5019607843, alpha: 0.32)) // #606080
    }

    private var fillStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.78, green: 0.78, blue: 0.78, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.42),
                .init(color: Color(#colorLiteral(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)), location: 1.00),
            ]
        }

        switch tone {
        case .blue:
            // gzeblue_mid.bmp: #AEBFE0 -> #BAC9E9 -> #99AEDF -> #B2C9FA -> #CAE5FF -> #D2F0FF
            return [
                .init(color: Color(#colorLiteral(red: 0.6823529412, green: 0.7490196078, blue: 0.8784313725, alpha: 1)), location: 0.00), // #AEBFE0
                .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.7882352941, blue: 0.9137254902, alpha: 1)), location: 0.20), // #BAC9E9
                .init(color: Color(#colorLiteral(red: 0.6, green: 0.6823529412, blue: 0.8745098039, alpha: 1)), location: 0.38), // #99AEDF
                .init(color: Color(#colorLiteral(red: 0.6980392157, green: 0.7882352941, blue: 0.9803921569, alpha: 1)), location: 0.68), // #B2C9FA
                .init(color: Color(#colorLiteral(red: 0.7921568627, green: 0.8980392157, blue: 1, alpha: 1)), location: 0.86), // #CAE5FF
                .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.9411764706, blue: 1, alpha: 1)), location: 1.00), // #D2F0FF
            ]
        case .red:
            // gzered_mid.bmp: #E1AEBE -> #E8B4C4 -> #DE93AB -> #FAAEC6 -> #FFC5E1 -> #FFD0ED
            return [
                .init(color: Color(#colorLiteral(red: 0.8823529412, green: 0.6823529412, blue: 0.7450980392, alpha: 1)), location: 0.00), // #E1AEBE
                .init(color: Color(#colorLiteral(red: 0.9098039216, green: 0.7058823529, blue: 0.768627451, alpha: 1)), location: 0.20), // #E8B4C4
                .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.5764705882, blue: 0.6705882353, alpha: 1)), location: 0.38), // #DE93AB
                .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.6823529412, blue: 0.7764705882, alpha: 1)), location: 0.68), // #FAAEC6
                .init(color: Color(#colorLiteral(red: 1, green: 0.7725490196, blue: 0.8823529412, alpha: 1)), location: 0.86), // #FFC5E1
                .init(color: Color(#colorLiteral(red: 1, green: 0.8156862745, blue: 0.9294117647, alpha: 1)), location: 1.00), // #FFD0ED
            ]
        case .green:
            // Classic mint-green gel matching grp_online.bmp
            return [
                .init(color: Color(#colorLiteral(red: 0.7568627451, green: 0.9137254902, blue: 0.6470588235, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1)), location: 0.38),
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9019607843, blue: 0.5411764706, alpha: 1)), location: 0.76),
                .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9529411765, blue: 0.8156862745, alpha: 1)), location: 1.00),
            ]
        }
    }

    // gzeblue_left/right.bmp (#0F3395/#283B93) & gzered_left/right.bmp (#950F33/#93283B) curved end-caps
    private var endcapDeepColor: Color {
        guard isEnabled else {
            return Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.5))
        }

        switch tone {
        case .blue:
            return Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 0.92)) // #283B93
        case .red:
            return Color(#colorLiteral(red: 0.5764705882, green: 0.1568627451, blue: 0.231372549, alpha: 0.92)) // #93283B
        case .green:
            return Color(#colorLiteral(red: 0.1803921569, green: 0.4901960784, blue: 0.1960784314, alpha: 0.88))
        }
    }

    private var endcapMidColor: Color {
        guard isEnabled else {
            return Color(#colorLiteral(red: 0.55, green: 0.55, blue: 0.55, alpha: 0.25))
        }

        switch tone {
        case .blue:
            return Color(#colorLiteral(red: 0.3215686275, green: 0.4588235294, blue: 0.7725490196, alpha: 0.55)) // #5275C5
        case .red:
            return Color(#colorLiteral(red: 0.7725490196, green: 0.3215686275, blue: 0.4588235294, alpha: 0.55)) // #C55275
        case .green:
            return Color(#colorLiteral(red: 0.337254902, green: 0.6392156863, blue: 0.3568627451, alpha: 0.5))
        }
    }

    private var fillBorderStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.56, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.70, green: 0.70, blue: 0.70, alpha: 1)), location: 1.00),
            ]
        }

        switch tone {
        case .blue:
            return [
                .init(color: Color(#colorLiteral(red: 0.3607843137, green: 0.4117647059, blue: 0.6666666667, alpha: 1)), location: 0.00), // #5C69AA
                .init(color: Color(#colorLiteral(red: 0.2117647059, green: 0.3294117647, blue: 0.6509803922, alpha: 1)), location: 0.45), // #3654A6
                .init(color: Color(#colorLiteral(red: 0.7568627451, green: 0.8745098039, blue: 1, alpha: 0.9)), location: 1.00), // #C1DFFF
            ]
        case .red:
            return [
                .init(color: Color(#colorLiteral(red: 0.6431372549, green: 0.3411764706, blue: 0.3921568627, alpha: 1)), location: 0.00), // #A45764
                .init(color: Color(#colorLiteral(red: 0.6509803922, green: 0.2117647059, blue: 0.3294117647, alpha: 1)), location: 0.45), // #A63654
                .init(color: Color(#colorLiteral(red: 1, green: 0.7568627451, blue: 0.8745098039, alpha: 0.9)), location: 1.00), // #FFC1DF
            ]
        case .green:
            return [
                .init(color: Color(#colorLiteral(red: 0.3450980392, green: 0.568627451, blue: 0.368627451, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.2705882353, green: 0.5176470588, blue: 0.2941176471, alpha: 1)), location: 0.45),
                .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.9411764706, blue: 0.7843137255, alpha: 0.9)), location: 1.00),
            ]
        }
    }
}
