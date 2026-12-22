//
//  RagnarokBadge.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/22.
//

import SwiftUI

/// Classic Ragnarok Online compact badge for counts and short tags (`icon_new.bmp`).
public struct RagnarokBadge: View {
    public enum Tone: Sendable, Hashable {
        /// Classic ice/royal blue tag.
        case blue
        /// Classic crimson alert / `NEW` badge (`icon_new.bmp`).
        case red
        /// Classic mint/emerald positive badge.
        case green
        /// Subtle silver-gray neutral tag.
        case neutral
    }

    private var label: Text
    private var tone: Tone

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    public var body: some View {
        let shape = ChamferedRectangle(chamfer: chamfer)

        label
            .font(metrics.font.badge)
            .foregroundStyle(foregroundColor)
            .shadow(color: textShadowColor, radius: 0, x: 0, y: 1)
            .lineLimit(1)
            .padding(.horizontal, horizontalPadding)
            .frame(minWidth: metrics.badgeHeight, minHeight: metrics.badgeHeight)
            .background {
                shape
                    .fill(
                        LinearGradient(
                            stops: fillStops,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .overlay {
                shape
                    .strokeBorder(borderColor, lineWidth: RagnarokMetrics.borderWidth)
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var chamfer: CGFloat {
        metrics.isLarge ? RagnarokMetrics.controlCornerRadius : RagnarokMetrics.insetCornerRadius
    }

    private var horizontalPadding: CGFloat {
        metrics.isLarge ? 6 : 4
    }

    private var foregroundColor: Color {
        guard isEnabled else {
            return .ragnarokTextDisabled
        }

        switch tone {
        case .blue, .red, .green:
            return Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)) // #FFFFFF
        case .neutral:
            return .ragnarokTextPrimary
        }
    }

    private var textShadowColor: Color {
        guard isEnabled else {
            return .clear
        }

        switch tone {
        case .blue:
            return Color(#colorLiteral(red: 0.1411764706, green: 0.2196078431, blue: 0.4588235294, alpha: 0.85))
        case .red:
            // icon_new.bmp deeper red edge around white glyph (#E52719)
            return Color(#colorLiteral(red: 0.6117647059, green: 0.1215686275, blue: 0.05882352941, alpha: 0.85))
        case .green:
            return Color(#colorLiteral(red: 0.1411764706, green: 0.3490196078, blue: 0.1607843137, alpha: 0.85))
        case .neutral:
            return .clear
        }
    }

    private var fillStops: [Gradient.Stop] {
        guard isEnabled else {
            return [
                .init(color: Color(#colorLiteral(red: 0.90, green: 0.90, blue: 0.90, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.82, green: 0.82, blue: 0.82, alpha: 1)), location: 1.00),
            ]
        }

        switch tone {
        case .blue:
            return [
                .init(color: Color(#colorLiteral(red: 0.4235294118, green: 0.5803921569, blue: 0.8784313725, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.2549019608, green: 0.4117647059, blue: 0.7529411765, alpha: 1)), location: 1.00),
            ]
        case .red:
            // icon_new.bmp: #EB574D / #EA4F43 -> #E52719
            return [
                .init(color: Color(#colorLiteral(red: 0.9215686275, green: 0.3411764706, blue: 0.3019607843, alpha: 1)), location: 0.00), // #EB574D
                .init(color: Color(#colorLiteral(red: 0.9176470588, green: 0.3098039216, blue: 0.262745098, alpha: 1)), location: 0.55), // #EA4F43
                .init(color: Color(#colorLiteral(red: 0.8980392157, green: 0.1529411765, blue: 0.09803921569, alpha: 1)), location: 1.00), // #E52719
            ]
        case .green:
            return [
                .init(color: Color(#colorLiteral(red: 0.3960784314, green: 0.7254901961, blue: 0.4235294118, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.2705882353, green: 0.5882352941, blue: 0.2941176471, alpha: 1)), location: 1.00),
            ]
        case .neutral:
            return [
                .init(color: Color(#colorLiteral(red: 0.968627451, green: 0.9725490196, blue: 0.9803921569, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.8784313725, green: 0.8901960784, blue: 0.9098039216, alpha: 1)), location: 1.00),
            ]
        }
    }

    private var borderColor: Color {
        guard isEnabled else {
            return Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1))
        }

        switch tone {
        case .blue:
            return Color(#colorLiteral(red: 0.1725490196, green: 0.262745098, blue: 0.5450980392, alpha: 1)) // #2C438B
        case .red:
            return Color(#colorLiteral(red: 0.6117647059, green: 0.1215686275, blue: 0.05882352941, alpha: 1)) // #9C1F0F
        case .green:
            return Color(#colorLiteral(red: 0.1764705882, green: 0.431372549, blue: 0.2, alpha: 1)) // #2D6E33
        case .neutral:
            return Color(#colorLiteral(red: 0.62, green: 0.62, blue: 0.64, alpha: 1))
        }
    }

    public init(_ titleKey: LocalizedStringKey, tone: Tone = .blue) {
        self.label = Text(titleKey)
        self.tone = tone
    }

    public init<S: StringProtocol>(_ title: S, tone: Tone = .blue) {
        self.label = Text(title)
        self.tone = tone
    }

    public init(_ count: Int, maxCount: Int = 99, tone: Tone = .red) {
        let text = count > maxCount ? "\(maxCount)+" : "\(count)"
        self.label = Text(text)
        self.tone = tone
    }
}
