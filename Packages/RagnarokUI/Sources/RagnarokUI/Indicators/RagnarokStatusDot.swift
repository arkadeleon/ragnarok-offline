//
//  RagnarokStatusDot.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/24.
//

import SwiftUI

/// Classic Ragnarok Online luminous gel status dot (`grp_online.bmp`, `grp_offline.bmp`, `grp_stun.bmp`).
public struct RagnarokStatusDot: View {
    public enum Tone: Sendable, Hashable {
        /// Classic mint-green online bead (`grp_online.bmp`).
        case green
        /// Classic ice-blue active bead.
        case blue
        /// Classic rose-red alert / stun bead (`grp_stun.bmp`).
        case red
        /// Classic pale-amber warning / away bead.
        case yellow
        /// Classic silver-white offline / neutral bead (`grp_offline.bmp`).
        case neutral
    }

    private var tone: Tone

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        let size = metrics.statusDotSize

        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        stops: fillStops,
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.55
                    )
                )

            Ellipse()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.72)), location: 0.0),
                            .init(color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0)), location: 1.0),
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.28
                    )
                )
                .frame(width: size * 0.52, height: size * 0.30)
                .offset(y: -size * 0.20)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [borderTopColor, borderBottomColor],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: RagnarokMetrics.borderWidth
                )
        }
        .frame(width: size, height: size)
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var fillStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.88, green: 0.88, blue: 0.88, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.93, green: 0.93, blue: 0.93, alpha: 1)), location: 0.68),
                .init(color: Color(#colorLiteral(red: 0.80, green: 0.80, blue: 0.80, alpha: 1)), location: 1.00),
            ]
        }

        switch tone {
        case .green:
            // grp_online.bmp: #B0E68A center -> #D5EAC6 halo -> #B8C8AE rim
            return [
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9019607843, blue: 0.5411764706, alpha: 1)), location: 0.00), // #B0E68A
                .init(color: Color(#colorLiteral(red: 0.8352941176, green: 0.9176470588, blue: 0.7764705882, alpha: 1)), location: 0.68), // #D5EAC6
                .init(color: Color(#colorLiteral(red: 0.7215686275, green: 0.7843137255, blue: 0.6823529412, alpha: 1)), location: 1.00), // #B8C8AE
            ]
        case .blue:
            // Classic ice-blue gel matching gzeblue
            return [
                .init(color: Color(#colorLiteral(red: 0.568627451, green: 0.7215686275, blue: 0.9607843137, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.8156862745, green: 0.9058823529, blue: 1, alpha: 1)), location: 0.68),
                .init(color: Color(#colorLiteral(red: 0.6431372549, green: 0.7176470588, blue: 0.8392156863, alpha: 1)), location: 1.00),
            ]
        case .red:
            // grp_stun.bmp: #ECA7AC center -> #F2D2D4 halo -> #CBB8BA rim
            return [
                .init(color: Color(#colorLiteral(red: 0.9254901961, green: 0.6549019608, blue: 0.6745098039, alpha: 1)), location: 0.00), // #ECA7AC
                .init(color: Color(#colorLiteral(red: 0.9490196078, green: 0.8235294118, blue: 0.831372549, alpha: 1)), location: 0.68), // #F2D2D4
                .init(color: Color(#colorLiteral(red: 0.7960784314, green: 0.7215686275, blue: 0.7294117647, alpha: 1)), location: 1.00), // #CBB8BA
            ]
        case .yellow:
            return [
                .init(color: Color(#colorLiteral(red: 0.9490196078, green: 0.8235294118, blue: 0.4470588235, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.9411764706, blue: 0.7843137255, alpha: 1)), location: 0.68),
                .init(color: Color(#colorLiteral(red: 0.8196078431, green: 0.7647058824, blue: 0.5882352941, alpha: 1)), location: 1.00),
            ]
        case .neutral:
            // grp_offline.bmp: #F0F0F0 center -> #FAFAFA halo -> #CCCCCC rim
            return [
                .init(color: Color(#colorLiteral(red: 0.9411764706, green: 0.9411764706, blue: 0.9411764706, alpha: 1)), location: 0.00), // #F0F0F0
                .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.9803921569, blue: 0.9803921569, alpha: 1)), location: 0.68), // #FAFAFA
                .init(color: Color(#colorLiteral(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)), location: 1.00), // #CCCCCC
            ]
        }
    }

    private var borderTopColor: Color {
        guard isEnabled else {
            return Color(#colorLiteral(red: 0.72, green: 0.72, blue: 0.72, alpha: 1))
        }

        switch tone {
        case .green:
            return Color(#colorLiteral(red: 0.6705882353, green: 0.7254901961, blue: 0.631372549, alpha: 1)) // #ABB9A1
        case .blue:
            return Color(#colorLiteral(red: 0.5490196078, green: 0.6352941176, blue: 0.7882352941, alpha: 1))
        case .red:
            return Color(#colorLiteral(red: 0.7294117647, green: 0.6588235294, blue: 0.6666666667, alpha: 1)) // #BAA8AA
        case .yellow:
            return Color(#colorLiteral(red: 0.7450980392, green: 0.6784313725, blue: 0.4862745098, alpha: 1))
        case .neutral:
            return Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1)) // #A9A9A9
        }
    }

    private var borderBottomColor: Color {
        guard isEnabled else {
            return Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.56, alpha: 1))
        }

        switch tone {
        case .green:
            return Color(#colorLiteral(red: 0.4980392157, green: 0.5529411765, blue: 0.4588235294, alpha: 1)) // #7F8D75
        case .blue:
            return Color(#colorLiteral(red: 0.3490196078, green: 0.4431372549, blue: 0.6274509804, alpha: 1))
        case .red:
            return Color(#colorLiteral(red: 0.5607843137, green: 0.4901960784, blue: 0.4941176471, alpha: 1)) // #8F7D7E
        case .yellow:
            return Color(#colorLiteral(red: 0.5803921569, green: 0.5019607843, blue: 0.3019607843, alpha: 1))
        case .neutral:
            return Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1)) // #6E6E6E
        }
    }

    public init(tone: Tone = .green) {
        self.tone = tone
    }
}
