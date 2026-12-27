//
//  RagnarokTitleBar.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/27.
//

import SwiftUI

/// Classic Ragnarok Online ice-blue water-ripple window title bar (`titlebar_left/mid/right.bmp`, `titlebar_fix.bmp`)
/// with a leading status orb, white-shadowed bold title, and customizable trailing orb buttons.
public struct RagnarokTitleBar<Trailing: View>: View {
    var title: Text?
    var showsStatusOrb: Bool
    var onStatusTap: (() -> Void)?
    var trailing: Trailing

    @Environment(\.controlSize) private var controlSize

    public var body: some View {
        HStack(spacing: 0) {
            if showsStatusOrb {
                if let onStatusTap {
                    RagnarokTitleBarButton(.status, action: onStatusTap)
                        .padding(.leading, metrics.isLarge ? 6 : 4)
                        .padding(.trailing, metrics.isLarge ? 4 : 2)
                } else {
                    OrbSurface(tone: .iceBlue)
                        .frame(width: metrics.titleBarOrbSize, height: metrics.titleBarOrbSize)
                        .padding(.leading, metrics.isLarge ? 8 : 6)
                        .padding(.trailing, metrics.isLarge ? 6 : 4)
                }
            }

            if let title {
                title
                    .font(metrics.font.windowTitle)
                    .foregroundStyle(.ragnarokTextPrimary)
                    .ragnarokTextShadow(color: .white)
                    .lineLimit(1)
                    .padding(.leading, showsStatusOrb ? 0 : (metrics.isLarge ? 8 : 6))
            }

            Spacer(minLength: metrics.isLarge ? 8 : 4)

            HStack(spacing: 0) {
                trailing
            }
            .padding(.trailing, metrics.isLarge ? 4 : 2)
        }
        .frame(height: metrics.titleBarHeight)
        .background {
            RagnarokTitleBarSurface()
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    public init(
        _ titleKey: LocalizedStringKey,
        showsStatusOrb: Bool = true,
        onStatusTap: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(titleKey)
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = trailing()
    }

    public init<S: StringProtocol>(
        _ title: S,
        showsStatusOrb: Bool = true,
        onStatusTap: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = Text(title)
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = trailing()
    }

    public init(
        _ title: Text? = nil,
        showsStatusOrb: Bool = true,
        onStatusTap: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = trailing()
    }
}

extension RagnarokTitleBar where Trailing == EmptyView {
    public init(
        _ titleKey: LocalizedStringKey,
        showsStatusOrb: Bool = true,
        onStatusTap: (() -> Void)? = nil
    ) {
        self.title = Text(titleKey)
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = EmptyView()
    }

    public init<S: StringProtocol>(
        _ title: S,
        showsStatusOrb: Bool = true,
        onStatusTap: (() -> Void)? = nil
    ) {
        self.title = Text(title)
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = EmptyView()
    }

    public init(
        _ title: Text? = nil,
        showsStatusOrb: Bool = false,
        onStatusTap: (() -> Void)? = nil
    ) {
        self.title = title
        self.showsStatusOrb = showsStatusOrb
        self.onStatusTap = onStatusTap
        self.trailing = EmptyView()
    }
}

// MARK: - Internal Surface

/// Authentic 16-row stepped ice-blue water-ripple surface (`titlebar_left/mid/right.bmp`).
private struct RagnarokTitleBarSurface: View {
    var body: some View {
        let shape = ChamferedRectangle(chamfer: RagnarokMetrics.windowCornerRadius, corners: .top)

        VStack(spacing: 0) {
            stripeGradient
                .overlay(alignment: .leading) {
                    Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.04))
                        .frame(width: RagnarokMetrics.borderWidth)
                }
                .overlay(alignment: .trailing) {
                    LinearGradient(
                        colors: [.clear, Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.06))],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: 12)
                }
                .clipShape(shape)
                .overlay {
                    topBorder
                }

            Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1))
                .frame(height: RagnarokMetrics.borderWidth)
        }
    }

    private var stripeGradient: LinearGradient {
        // Exact 16-row stepped ice-blue ripple sampled from basic_interface/titlebar_mid.bmp (y = 0...15)
        let colors: [Color] = [
            Color(#colorLiteral(red: 0.5098039216, green: 0.5803921569, blue: 0.7843137255, alpha: 1)), // #8294C8
            Color(#colorLiteral(red: 0.7019607843, green: 0.7568627451, blue: 0.8666666667, alpha: 1)), // #B3C1DD
            Color(#colorLiteral(red: 0.6862745098, green: 0.7450980392, blue: 0.8666666667, alpha: 1)), // #AFBEDD
            Color(#colorLiteral(red: 0.7921568627, green: 0.831372549, blue: 0.9137254902, alpha: 1)), // #CAD4E9
            Color(#colorLiteral(red: 0.6941176471, green: 0.768627451, blue: 0.9058823529, alpha: 1)), // #B1C4E7
            Color(#colorLiteral(red: 0.7176470588, green: 0.7764705882, blue: 0.9098039216, alpha: 1)), // #B7C6E8
            Color(#colorLiteral(red: 0.6, green: 0.6823529412, blue: 0.8509803922, alpha: 1)), // #99AED9
            Color(#colorLiteral(red: 0.6549019608, green: 0.7294117647, blue: 0.8862745098, alpha: 1)), // #A7BAE2
            Color(#colorLiteral(red: 0.6196078431, green: 0.7137254902, blue: 0.8941176471, alpha: 1)), // #9EB6E4
            Color(#colorLiteral(red: 0.7215686275, green: 0.7921568627, blue: 0.9450980392, alpha: 1)), // #B8CAF1
            Color(#colorLiteral(red: 0.6862745098, green: 0.768627451, blue: 0.9411764706, alpha: 1)), // #AFC4F0
            Color(#colorLiteral(red: 0.7921568627, green: 0.8745098039, blue: 0.9843137255, alpha: 1)), // #CADFFB
            Color(#colorLiteral(red: 0.7450980392, green: 0.8470588235, blue: 0.9490196078, alpha: 1)), // #BED8F2
            Color(#colorLiteral(red: 0.862745098, green: 0.9450980392, blue: 0.9921568627, alpha: 1)), // #DCF1FD
            Color(#colorLiteral(red: 0.7725490196, green: 0.8705882353, blue: 0.9529411765, alpha: 1)), // #C5DEF3
            Color(#colorLiteral(red: 0.8235294118, green: 0.9176470588, blue: 0.9882352941, alpha: 1)), // #D2EAFC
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

    private var topBorder: some View {
        GeometryReader { geometry in
            let half = RagnarokMetrics.borderWidth / 2
            let cut = RagnarokMetrics.windowCornerRadius

            Path { path in
                path.move(to: CGPoint(x: half, y: geometry.size.height))
                path.addLine(to: CGPoint(x: half, y: cut))
                path.addLine(to: CGPoint(x: cut, y: half))
                path.addLine(to: CGPoint(x: geometry.size.width - cut, y: half))
                path.addLine(to: CGPoint(x: geometry.size.width - half, y: cut))
                path.addLine(to: CGPoint(x: geometry.size.width - half, y: geometry.size.height))
            }
            .stroke(
                LinearGradient(
                    stops: [
                        .init(color: Color(#colorLiteral(red: 0.8392156863, green: 0.8784313725, blue: 0.9490196078, alpha: 1)), location: 0), // #D6E0F2
                        .init(color: Color(#colorLiteral(red: 0.5098039216, green: 0.5803921569, blue: 0.7843137255, alpha: 1)), location: min(4 / max(geometry.size.width, 1), 1)), // #8294C8
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                lineWidth: RagnarokMetrics.borderWidth
            )
        }
        .allowsHitTesting(false)
    }
}
