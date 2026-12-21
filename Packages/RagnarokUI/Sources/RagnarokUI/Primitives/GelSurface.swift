//
//  GelSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct GelSurface: View {
    enum Tone: String, CaseIterable, Sendable, Hashable {
        case silver
        case iceBlue
        case disabled
    }

    var tone: Tone = .silver
    var chamfer: CGFloat = RagnarokMetrics.controlCornerRadius
    var corners: ChamferedCorners = .all
    var showsBorder: Bool = true

    var body: some View {
        let shape = ChamferedRectangle(chamfer: chamfer, corners: corners)
        let showsLeadingSide = corners.contains(.topLeading) || corners.contains(.bottomLeading)
        let showsTrailingSide = corners.contains(.topTrailing) || corners.contains(.bottomTrailing)

        GeometryReader { proxy in
            let sideWidth = min(5, max(3, proxy.size.width * 0.08))
            ZStack {
                shape
                    .fill(
                        LinearGradient(
                            stops: stops,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                // Soft 3D pillow side-wall shading along outer edges (btn_out_left / btn_over_left)
                HStack(spacing: 0) {
                    if showsLeadingSide {
                        LinearGradient(
                            colors: [sideShadowColor, .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: sideWidth)
                    }

                    Spacer(minLength: 0)

                    if showsTrailingSide {
                        LinearGradient(
                            colors: [.clear, sideShadowColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: sideWidth)
                    }
                }
                .clipShape(shape)

                if showsBorder {
                    shape
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1)), location: 0.0),
                                    .init(color: Color(#colorLiteral(red: 0.6941176471, green: 0.6941176471, blue: 0.6941176471, alpha: 1)), location: 0.72),
                                    .init(color: Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1)), location: 1.0),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: RagnarokMetrics.borderWidth
                        )
                }
            }
        }
    }

    private var stops: [Gradient.Stop] {
        switch tone {
        case .silver:
            [
                .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.8705882353, blue: 0.8705882353, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.9411764706, green: 0.9411764706, blue: 0.9411764706, alpha: 1)), location: 0.22),
                .init(color: Color(#colorLiteral(red: 0.8588235294, green: 0.8588235294, blue: 0.8588235294, alpha: 1)), location: 0.25),
                .init(color: Color(#colorLiteral(red: 0.9058823529, green: 0.9058823529, blue: 0.9058823529, alpha: 1)), location: 0.30),
                .init(color: Color(#colorLiteral(red: 0.9960784314, green: 0.9960784314, blue: 0.9960784314, alpha: 1)), location: 0.78),
                .init(color: Color(#colorLiteral(red: 0.9843137255, green: 0.9843137255, blue: 0.9843137255, alpha: 1)), location: 1.00),
            ]
        case .iceBlue:
            [
                .init(color: Color(#colorLiteral(red: 0.7764705882, green: 0.8039215686, blue: 0.8588235294, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.737254902, green: 0.8, blue: 0.9176470588, alpha: 1)), location: 0.22),
                .init(color: Color(#colorLiteral(red: 0.6431372549, green: 0.7098039216, blue: 0.8352941176, alpha: 1)), location: 0.25),
                .init(color: Color(#colorLiteral(red: 0.662745098, green: 0.737254902, blue: 0.8784313725, alpha: 1)), location: 0.30),
                .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.8117647059, blue: 0.9725490196, alpha: 1)), location: 0.78),
                .init(color: Color(#colorLiteral(red: 0.8549019608, green: 0.8941176471, blue: 0.968627451, alpha: 1)), location: 1.00),
            ]
        case .disabled:
            [
                .init(color: Color(#colorLiteral(red: 0.8039215686, green: 0.8039215686, blue: 0.8039215686, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.7921568627, green: 0.7921568627, blue: 0.7921568627, alpha: 1)), location: 0.22),
                .init(color: Color(#colorLiteral(red: 0.7058823529, green: 0.7058823529, blue: 0.7058823529, alpha: 1)), location: 0.25),
                .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.7294117647, blue: 0.7294117647, alpha: 1)), location: 0.30),
                .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.8235294118, blue: 0.8235294118, alpha: 1)), location: 0.78),
                .init(color: Color(#colorLiteral(red: 0.8862745098, green: 0.8862745098, blue: 0.8862745098, alpha: 1)), location: 1.00),
            ]
        }
    }

    private var sideShadowColor: Color {
        switch tone {
        case .silver:
            Color(#colorLiteral(red: 0.6941176471, green: 0.6941176471, blue: 0.6941176471, alpha: 0.52))
        case .iceBlue:
            Color(#colorLiteral(red: 0.568627451, green: 0.6352941176, blue: 0.768627451, alpha: 0.55))
        case .disabled:
            Color(#colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.6274509804, alpha: 0.45))
        }
    }
}
