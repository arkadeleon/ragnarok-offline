//
//  OrbSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct OrbSurface: View {
    enum Tone: String, CaseIterable, Sendable, Hashable {
        case iceBlue
        case silver
        case disabled
    }

    var tone: Tone
    var isPressed: Bool
    var showsBorder: Bool

    var body: some View {
        GeometryReader { proxy in
            let diameter = min(proxy.size.width, proxy.size.height)
            let radius = diameter / 2
            let highlightColor = Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.92))
            ZStack {
                // Spherical body shading: darker around the full circumference for 3D curvature
                Circle()
                    .fill(
                        RadialGradient(
                            stops: [
                                .init(color: midColor, location: 0.0),
                                .init(color: topColor, location: 0.72),
                                .init(color: rimTopColor, location: 1.0),
                            ],
                            center: UnitPoint(x: 0.5, y: 0.44),
                            startRadius: 0,
                            endRadius: radius * 1.15
                        )
                    )

                // Soft internal lower caustic glow (contained inside the dark rim, like sys_base_on)
                Circle()
                    .fill(
                        RadialGradient(
                            stops: [
                                .init(color: bottomGlowColor.opacity(isPressed ? 0.45 : 0.92), location: 0.0),
                                .init(color: bottomGlowColor.opacity(isPressed ? 0.18 : 0.42), location: 0.55),
                                .init(color: .clear, location: 1.0),
                            ],
                            center: UnitPoint(x: 0.5, y: 0.76),
                            startRadius: 0,
                            endRadius: radius * 0.78
                        )
                    )

                // Soft feathered top specular highlight
                Ellipse()
                    .fill(
                        RadialGradient(
                            stops: [
                                .init(color: highlightColor.opacity(isPressed ? 0.55 : 0.92), location: 0.0),
                                .init(color: highlightColor.opacity(0.0), location: 1.0),
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: radius * 0.42
                        )
                    )
                    .frame(width: diameter * 0.52, height: diameter * 0.28)
                    .offset(y: -diameter * 0.24)

                if showsBorder {
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [rimTopColor, rimBottomColor],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: RagnarokMetrics.borderWidth
                        )
                }
            }
            .frame(width: diameter, height: diameter)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var topColor: Color {
        switch tone {
        case .iceBlue:
            Color(#colorLiteral(red: 0.2470588235, green: 0.4352941176, blue: 0.7647058824, alpha: 1))
        case .silver:
            Color(#colorLiteral(red: 0.6274509804, green: 0.6509803922, blue: 0.6980392157, alpha: 1))
        case .disabled:
            Color(#colorLiteral(red: 0.6784313725, green: 0.6784313725, blue: 0.6784313725, alpha: 1))
        }
    }

    private var midColor: Color {
        switch tone {
        case .iceBlue:
            Color(#colorLiteral(red: 0.3882352941, green: 0.6431372549, blue: 1, alpha: 1))
        case .silver:
            Color(#colorLiteral(red: 0.8235294118, green: 0.8431372549, blue: 0.8784313725, alpha: 1))
        case .disabled:
            Color(#colorLiteral(red: 0.7843137255, green: 0.7843137255, blue: 0.7843137255, alpha: 1))
        }
    }

    private var bottomGlowColor: Color {
        switch tone {
        case .iceBlue:
            Color(#colorLiteral(red: 0.8784313725, green: 0.9882352941, blue: 1, alpha: 1))
        case .silver:
            Color(#colorLiteral(red: 0.9803921569, green: 0.9882352941, blue: 1, alpha: 1))
        case .disabled:
            Color(#colorLiteral(red: 0.9098039216, green: 0.9098039216, blue: 0.9098039216, alpha: 1))
        }
    }

    private var rimTopColor: Color {
        switch tone {
        case .iceBlue:
            Color(#colorLiteral(red: 0.2, green: 0.337254902, blue: 0.5764705882, alpha: 1))
        case .silver:
            Color(#colorLiteral(red: 0.4392156863, green: 0.4549019608, blue: 0.4862745098, alpha: 1))
        case .disabled:
            Color(#colorLiteral(red: 0.5098039216, green: 0.5098039216, blue: 0.5098039216, alpha: 1))
        }
    }

    private var rimBottomColor: Color {
        switch tone {
        case .iceBlue:
            Color(#colorLiteral(red: 0.4980392157, green: 0.6980392157, blue: 1, alpha: 1))
        case .silver:
            Color(#colorLiteral(red: 0.7254901961, green: 0.7450980392, blue: 0.7803921569, alpha: 1))
        case .disabled:
            Color(#colorLiteral(red: 0.6980392157, green: 0.6980392157, blue: 0.6980392157, alpha: 1))
        }
    }

    init(
        tone: Tone = .iceBlue,
        isPressed: Bool = false,
        showsBorder: Bool = true
    ) {
        self.tone = tone
        self.isPressed = isPressed
        self.showsBorder = showsBorder
    }
}
