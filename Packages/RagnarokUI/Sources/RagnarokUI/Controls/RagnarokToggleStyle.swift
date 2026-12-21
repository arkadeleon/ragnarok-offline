//
//  RagnarokToggleStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic Ragnarok Online toggle style supporting both `ON`/`OFF` chamfered badges (`grp_online/offline`) and sharp checkboxes (`checkbox_0/1`).
public struct RagnarokToggleStyle: ToggleStyle {
    public enum Variant: Sendable, Hashable {
        /// Classic `ON` (mint green) / `OFF` (silver white) chamfered badge (`grp_online.bmp` / `grp_offline.bmp`).
        case badge
        /// Classic sharp square checkbox with bold overflowing checkmark (`checkbox_0.bmp` / `checkbox_1.bmp`).
        case checkbox
    }

    var variant: Variant

    public init(variant: Variant = .badge) {
        self.variant = variant
    }

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokToggleBody(configuration: configuration, variant: variant)
    }
}

extension ToggleStyle where Self == RagnarokToggleStyle {
    /// Classic Ragnarok Online `ON` / `OFF` chamfered badge toggle style.
    public static var ragnarok: RagnarokToggleStyle {
        RagnarokToggleStyle(variant: .badge)
    }

    /// Classic Ragnarok Online sharp checkbox toggle style (`checkbox_0` / `checkbox_1`).
    public static var ragnarokCheckbox: RagnarokToggleStyle {
        RagnarokToggleStyle(variant: .checkbox)
    }
}

// MARK: - Internal Implementation

private struct RagnarokToggleBody: View {
    var configuration: ToggleStyleConfiguration
    var variant: RagnarokToggleStyle.Variant

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: spacing) {
                switch variant {
                case .badge:
                    RagnarokToggleOnOffBadge(
                        isOn: configuration.isOn,
                        isEnabled: isEnabled,
                        size: badgeSize
                    )
                case .checkbox:
                    RagnarokCheckboxMark(
                        isChecked: configuration.isOn,
                        isEnabled: isEnabled,
                        isHovered: isHovering,
                        size: metrics.checkboxSize
                    )
                }

                configuration.label
                    .font(metrics.font.body)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
            }
            .padding(.horizontal, metrics.isLarge ? 6 : 4)
            .padding(.vertical, variant == .badge ? 0 : (metrics.isLarge ? 4 : 2))
            .frame(height: variant == .badge ? (metrics.isLarge ? 28 : 20) : nil)
            .overlay {
                if variant == .badge && isHovering && isEnabled {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .strokeBorder(
                            Color(#colorLiteral(red: 0.768627451, green: 0.8588235294, blue: 0.9882352941, alpha: 1)),
                            lineWidth: RagnarokMetrics.borderWidth
                        )
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var badgeSize: CGFloat {
        metrics.isLarge ? 22 : 16
    }

    private var spacing: CGFloat {
        metrics.isLarge ? 8 : 6
    }
}

/// Chamfered `15x15` `ON` (mint green) / `OFF` (silver white) badge from `grp_online.bmp` & `grp_offline.bmp`.
private struct RagnarokToggleOnOffBadge: View {
    var isOn: Bool
    var isEnabled: Bool
    var size: CGFloat

    var body: some View {
        let shape = ChamferedRectangle(chamfer: chamfer)

        ZStack {
            shape
                .fill(LinearGradient(stops: fillStops, startPoint: .top, endPoint: .bottom))

            shape
                .strokeBorder(
                    LinearGradient(stops: borderStops, startPoint: .top, endPoint: .bottom),
                    lineWidth: RagnarokMetrics.borderWidth
                )

            Text(isOn ? "ON" : "OFF")
                .font(.system(size: fontSize, weight: .bold))
                .tracking(-0.3)
                .foregroundStyle(labelColor)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 1.5)
        }
        .frame(width: size, height: size)
    }

    private var fillStops: [Gradient.Stop] {
        if !isEnabled {
            return [
                .init(color: Color(#colorLiteral(red: 0.8588235294, green: 0.8588235294, blue: 0.8588235294, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.9176470588, green: 0.9176470588, blue: 0.9176470588, alpha: 1)), location: 1.00),
            ]
        }
        if isOn {
            // grp_online.bmp: #CDE2BF -> #C1E9A5 -> #B0E68A -> #CEEFB6 -> #DFF3D0
            return [
                .init(color: Color(#colorLiteral(red: 0.8039215686, green: 0.8862745098, blue: 0.7490196078, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.7568627451, green: 0.9137254902, blue: 0.6470588235, alpha: 1)), location: 0.28),
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9019607843, blue: 0.5411764706, alpha: 1)), location: 0.52),
                .init(color: Color(#colorLiteral(red: 0.8078431373, green: 0.937254902, blue: 0.7137254902, alpha: 1)), location: 0.80),
                .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9529411765, blue: 0.8156862745, alpha: 1)), location: 1.00),
            ]
        }
        // grp_offline.bmp: #DFDFDF -> #F3F3F3 -> #FAFAFA -> #FFFFFF
        return [
            .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.8745098039, blue: 0.8745098039, alpha: 1)), location: 0.00),
            .init(color: Color(#colorLiteral(red: 0.9529411765, green: 0.9529411765, blue: 0.9529411765, alpha: 1)), location: 0.28),
            .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.9803921569, blue: 0.9803921569, alpha: 1)), location: 0.56),
            .init(color: Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)), location: 1.00),
        ]
    }

    private var borderStops: [Gradient.Stop] {
        if isOn && isEnabled {
            // grp_online.bmp rim: #AAB5A3 -> #B1BBAA -> #7F8D75
            return [
                .init(color: Color(#colorLiteral(red: 0.6666666667, green: 0.7098039216, blue: 0.6392156863, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.6941176471, green: 0.7333333333, blue: 0.6666666667, alpha: 1)), location: 0.70),
                .init(color: Color(#colorLiteral(red: 0.4980392157, green: 0.5529411765, blue: 0.4588235294, alpha: 1)), location: 1.00),
            ]
        }
        // grp_offline.bmp rim: #A9A9A9 -> #B1B1B1 -> #6E6E6E
        return [
            .init(color: Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1)), location: 0.00),
            .init(color: Color(#colorLiteral(red: 0.6941176471, green: 0.6941176471, blue: 0.6941176471, alpha: 1)), location: 0.70),
            .init(color: Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1)), location: 1.00),
        ]
    }

    private var labelColor: Color {
        if !isEnabled {
            return .ragnarokTextDisabled
        }
        // Classic royal navy text (#0F3395) from grp_online.bmp / grp_offline.bmp
        return Color(#colorLiteral(red: 0.05882352941, green: 0.2, blue: 0.5843137255, alpha: 1))
    }

    private var chamfer: CGFloat {
        size * 0.2
    }

    private var fontSize: CGFloat {
        isOn ? size * 0.44 : size * 0.38
    }
}

/// Classic sharp checkbox (`checkbox_0.bmp` / `checkbox_1.bmp`) with bold checkmark slightly overflowing the top-right corner.
private struct RagnarokCheckboxMark: View {
    var isChecked: Bool
    var isEnabled: Bool
    var isHovered: Bool
    var size: CGFloat

    var body: some View {
        Rectangle()
            .fill(fillColor)
            .overlay {
                Rectangle()
                    .strokeBorder(borderColor, lineWidth: RagnarokMetrics.borderWidth)
            }
            .frame(width: size, height: size)
            .overlay {
                if isChecked {
                    CheckboxTickShape()
                        .stroke(
                            isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled,
                            style: StrokeStyle(
                                lineWidth: size * 0.18,
                                lineCap: .square,
                                lineJoin: .miter
                            )
                        )
                        .frame(width: size * 1.18, height: size * 1.18)
                        .offset(x: size * 0.08, y: -size * 0.08)
                }
            }
    }

    private var borderColor: Color {
        if !isEnabled {
            return Color(#colorLiteral(red: 0.65, green: 0.65, blue: 0.65, alpha: 1))
        }
        if isHovered {
            return .ragnarokBorderAccent
        }
        return Color(#colorLiteral(red: 0.4274509804, green: 0.4274509804, blue: 0.4274509804, alpha: 1))
    }

    private var fillColor: Color {
        if !isEnabled {
            return Color(#colorLiteral(red: 0.9019607843, green: 0.9019607843, blue: 0.9019607843, alpha: 1))
        }
        return Color(#colorLiteral(red: 0.9607843137, green: 0.9607843137, blue: 0.9607843137, alpha: 1))
    }
}

private struct CheckboxTickShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.14, y: rect.minY + rect.height * 0.50))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.42, y: rect.maxY - rect.height * 0.18))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.06, y: rect.minY + rect.height * 0.10))
        return path
    }
}
