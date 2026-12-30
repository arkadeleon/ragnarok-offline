//
//  GameTitleBar.swift
//  RagnarokGame
//
//  Created by Leon Li on 2025/4/11.
//

import SwiftUI

struct GameTitleBarDragAreaPreferenceKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

struct GameTitleBar: View {
    var title: Text?
    var closeAction: (() -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 0) {
                if let title {
                    GameTitleBarButtonBackground(isPressed: false)
                        .frame(width: 11, height: 11)
                        .padding(.leading, 6)
                        .padding(.trailing, 4)

                    title
                        .font(.game(size: 11, weight: .bold))
                        .foregroundStyle(Color.gameLabel)
                        .shadow(color: .white, radius: 0, x: 1, y: 1)
                        .lineLimit(1)
                }

                Spacer()
            }
            .frame(maxHeight: .infinity)
            .anchorPreference(key: GameTitleBarDragAreaPreferenceKey.self, value: .bounds) { $0 }

            if let closeAction {
                GameCloseButton(action: closeAction)
            }
        }
        .frame(height: 17)
        .background {
            background
        }
    }

    private var background: some View {
        // basic_interface/titlebar_left.bmp
        // basic_interface/titlebar_mid.bmp
        // basic_interface/titlebar_right.bmp
        VStack(spacing: 0) {
            stripeGradient
                .overlay(alignment: .leading) {
                    Color.white.opacity(0.035)
                        .frame(width: 1)
                }
                .overlay(alignment: .trailing) {
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.06)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 12)
                }
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 3, style: .circular))
                .overlay {
                    border
                }

            Color.black
                .frame(height: 1)
        }
    }

    private var stripeGradient: LinearGradient {
        let colors: [Color] = [
            Color(#colorLiteral(red: 0.5098039216, green: 0.5803921569, blue: 0.7843137255, alpha: 1)),
            Color(#colorLiteral(red: 0.7019607843, green: 0.7568627451, blue: 0.8666666667, alpha: 1)),
            Color(#colorLiteral(red: 0.6862745098, green: 0.7450980392, blue: 0.8666666667, alpha: 1)),
            Color(#colorLiteral(red: 0.7921568627, green: 0.831372549, blue: 0.9137254902, alpha: 1)),
            Color(#colorLiteral(red: 0.6941176471, green: 0.768627451, blue: 0.9058823529, alpha: 1)),
            Color(#colorLiteral(red: 0.7176470588, green: 0.7764705882, blue: 0.9098039216, alpha: 1)),
            Color(#colorLiteral(red: 0.6, green: 0.6823529412, blue: 0.8509803922, alpha: 1)),
            Color(#colorLiteral(red: 0.6549019608, green: 0.7294117647, blue: 0.8862745098, alpha: 1)),
            Color(#colorLiteral(red: 0.6196078431, green: 0.7137254902, blue: 0.8941176471, alpha: 1)),
            Color(#colorLiteral(red: 0.7215686275, green: 0.7921568627, blue: 0.9450980392, alpha: 1)),
            Color(#colorLiteral(red: 0.6862745098, green: 0.768627451, blue: 0.9411764706, alpha: 1)),
            Color(#colorLiteral(red: 0.7921568627, green: 0.8745098039, blue: 0.9843137255, alpha: 1)),
            Color(#colorLiteral(red: 0.7450980392, green: 0.8470588235, blue: 0.9490196078, alpha: 1)),
            Color(#colorLiteral(red: 0.862745098, green: 0.9450980392, blue: 0.9921568627, alpha: 1)),
            Color(#colorLiteral(red: 0.7725490196, green: 0.8705882353, blue: 0.9529411765, alpha: 1)),
            Color(#colorLiteral(red: 0.8235294118, green: 0.9176470588, blue: 0.9882352941, alpha: 1)),
        ]

        return LinearGradient(
            stops: colors.enumerated().flatMap { row, color in
                [
                    Gradient.Stop(color: color, location: CGFloat(row) / 16),
                    Gradient.Stop(color: color, location: CGFloat(row + 1) / 16),
                ]
            },
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var border: some View {
        ZStack(alignment: .leading) {
            Color(#colorLiteral(red: 0.5098039216, green: 0.5803921569, blue: 0.7843137255, alpha: 1))

            LinearGradient(
                colors: [
                    Color(#colorLiteral(red: 0.8392156863, green: 0.8784313725, blue: 0.9490196078, alpha: 1)),
                    Color(#colorLiteral(red: 0.5098039216, green: 0.5803921569, blue: 0.7843137255, alpha: 1)),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: 4)
        }
        .mask {
            GameTitleBarBorderShape()
                .stroke(lineWidth: 1)
        }
        .allowsHitTesting(false)
    }

    init(_ title: Text? = nil, closeAction: (() -> Void)? = nil) {
        self.title = title
        self.closeAction = closeAction
    }
}

private struct GameTitleBarBorderShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0.5, y: 3))
        path.addArc(
            center: CGPoint(x: 3, y: 3),
            radius: 2.5,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.width - 3, y: 0.5))
        path.addArc(
            center: CGPoint(x: rect.width - 3, y: 3),
            radius: 2.5,
            startAngle: .degrees(270),
            endAngle: .degrees(360),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.width - 0.5, y: rect.height))
        return path
    }
}

#Preview {
    GameTitleBar(Text(verbatim: "message"))
        .frame(width: 280)
        .padding()
}
