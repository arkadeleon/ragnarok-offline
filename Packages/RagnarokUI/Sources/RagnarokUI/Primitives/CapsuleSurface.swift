//
//  CapsuleSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/26.
//

import SwiftUI

/// Classic Ragnarok Online glossy glass-tube capsule surface (`gzeblue_*`, `gzered_*`, `scroll0bar_*`, `scroll1bar_*`).
struct CapsuleSurface: View {
    enum Tone: String, CaseIterable, Sendable, Hashable {
        case blue
        case red
        case green
        case disabled
    }

    enum Style: String, CaseIterable, Sendable, Hashable {
        /// Recessed gauge / progress bar fill (`gzeblue_*`, `gzered_*`) with soft bright bottom rim.
        case bar
        /// Interactive slider / scrollbar thumb (`scroll0bar_*`, `scroll1bar_*`) with crisp full rim.
        case thumb
    }

    var tone: Tone = .blue
    var style: Style = .bar
    var axis: Axis = .horizontal
    var isHighlighted: Bool = false
    var borderWidth: CGFloat = 0.75

    var body: some View {
        GeometryReader { proxy in
            let thickness = axis == .horizontal ? proxy.size.height : proxy.size.width
            let length = axis == .horizontal ? proxy.size.width : proxy.size.height
            let capLength = min(thickness * 0.55, length * 0.5)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: fillStops,
                        startPoint: axis == .horizontal ? .top : .leading,
                        endPoint: axis == .horizontal ? .bottom : .trailing
                    )
                )
                .overlay {
                    endcapOverlay(capLength: capLength)
                        .clipShape(Capsule())
                }
                .overlay {
                    Capsule()
                        .strokeBorder(
                            LinearGradient(stops: borderStops, startPoint: .top, endPoint: .bottom),
                            lineWidth: borderWidth
                        )
                }
        }
    }

    private var fillStops: [Gradient.Stop] {
        switch axis {
        case .horizontal:
            horizontalFillStops
        case .vertical:
            verticalFillStops
        }
    }

    // gzeblue_mid.bmp / gzered_mid.bmp / scroll1bar_mid.bmp glossy horizontal glass capsule
    private var horizontalFillStops: [Gradient.Stop] {
        switch tone {
        case .blue:
            if isHighlighted {
                return [
                    .init(color: Color(#colorLiteral(red: 0.7254901961, green: 0.8039215686, blue: 0.9607843137, alpha: 1)), location: 0.00),
                    .init(color: Color(#colorLiteral(red: 0.568627451, green: 0.6901960784, blue: 0.9254901961, alpha: 1)), location: 0.38),
                    .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9568627451, blue: 1, alpha: 1)), location: 0.84),
                    .init(color: Color(#colorLiteral(red: 0.8588235294, green: 0.9607843137, blue: 1, alpha: 1)), location: 1.00),
                ]
            }
            return [
                .init(color: Color(#colorLiteral(red: 0.6823529412, green: 0.7490196078, blue: 0.8784313725, alpha: 1)), location: 0.00), // #AEBFE0
                .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.7882352941, blue: 0.9137254902, alpha: 1)), location: 0.20), // #BAC9E9
                .init(color: Color(#colorLiteral(red: 0.6, green: 0.6823529412, blue: 0.8745098039, alpha: 1)), location: 0.38), // #99AEDF
                .init(color: Color(#colorLiteral(red: 0.6980392157, green: 0.7882352941, blue: 0.9803921569, alpha: 1)), location: 0.68), // #B2C9FA
                .init(color: Color(#colorLiteral(red: 0.7921568627, green: 0.8980392157, blue: 1, alpha: 1)), location: 0.86), // #CAE5FF
                .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.9411764706, blue: 1, alpha: 1)), location: 1.00), // #D2F0FF
            ]
        case .red:
            return [
                .init(color: Color(#colorLiteral(red: 0.8823529412, green: 0.6823529412, blue: 0.7450980392, alpha: 1)), location: 0.00), // #E1AEBE
                .init(color: Color(#colorLiteral(red: 0.9098039216, green: 0.7058823529, blue: 0.768627451, alpha: 1)), location: 0.20), // #E8B4C4
                .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.5764705882, blue: 0.6705882353, alpha: 1)), location: 0.38), // #DE93AB
                .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.6823529412, blue: 0.7764705882, alpha: 1)), location: 0.68), // #FAAEC6
                .init(color: Color(#colorLiteral(red: 1, green: 0.7725490196, blue: 0.8823529412, alpha: 1)), location: 0.86), // #FFC5E1
                .init(color: Color(#colorLiteral(red: 1, green: 0.8156862745, blue: 0.9294117647, alpha: 1)), location: 1.00), // #FFD0ED
            ]
        case .green:
            return [
                .init(color: Color(#colorLiteral(red: 0.7568627451, green: 0.9137254902, blue: 0.6470588235, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1)), location: 0.38),
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9019607843, blue: 0.5411764706, alpha: 1)), location: 0.76),
                .init(color: Color(#colorLiteral(red: 0.8745098039, green: 0.9529411765, blue: 0.8156862745, alpha: 1)), location: 1.00),
            ]
        case .disabled:
            return [
                .init(color: Color(#colorLiteral(red: 0.78, green: 0.78, blue: 0.78, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.42),
                .init(color: Color(#colorLiteral(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)), location: 1.00),
            ]
        }
    }

    // scroll0bar_mid.bmp cylindrical vertical glass capsule
    private var verticalFillStops: [Gradient.Stop] {
        switch tone {
        case .blue:
            return [
                .init(color: Color(#colorLiteral(red: 0.4352941176, green: 0.5529411765, blue: 0.8156862745, alpha: 1)), location: 0.00), // #6F8DD0
                .init(color: Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)), location: 0.22), // #7F9DDE
                .init(color: Color(#colorLiteral(red: 0.5843137255, green: 0.6901960784, blue: 0.9098039216, alpha: 1)), location: 0.50), // #95B0E8
                .init(color: Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)), location: 0.78), // #7F9DDE
                .init(color: Color(#colorLiteral(red: 0.4352941176, green: 0.5529411765, blue: 0.8156862745, alpha: 1)), location: 1.00), // #6F8DD0
            ]
        case .red:
            return [
                .init(color: Color(#colorLiteral(red: 0.8156862745, green: 0.4352941176, blue: 0.5529411765, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.9098039216, green: 0.5843137255, blue: 0.6901960784, alpha: 1)), location: 0.50),
                .init(color: Color(#colorLiteral(red: 0.8156862745, green: 0.4352941176, blue: 0.5529411765, alpha: 1)), location: 1.00),
            ]
        case .green:
            return [
                .init(color: Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9019607843, blue: 0.5411764706, alpha: 1)), location: 0.50),
                .init(color: Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1)), location: 1.00),
            ]
        case .disabled:
            return [
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.84, green: 0.84, blue: 0.84, alpha: 1)), location: 0.50),
                .init(color: Color(#colorLiteral(red: 0.68, green: 0.68, blue: 0.68, alpha: 1)), location: 1.00),
            ]
        }
    }

    // Curved end-cap shading (gzeblue/gzered_left/right.bmp, scroll0bar_up/down.bmp, scroll1bar_left/right.bmp)
    private var endcapDeepColor: Color {
        switch tone {
        case .blue:
            Color(#colorLiteral(red: 0.1568627451, green: 0.231372549, blue: 0.5764705882, alpha: 0.90)) // #283B93
        case .red:
            Color(#colorLiteral(red: 0.5764705882, green: 0.1568627451, blue: 0.231372549, alpha: 0.90)) // #93283B
        case .green:
            Color(#colorLiteral(red: 0.1803921569, green: 0.4901960784, blue: 0.1960784314, alpha: 0.88))
        case .disabled:
            Color(#colorLiteral(red: 0.45, green: 0.45, blue: 0.45, alpha: 0.48))
        }
    }

    private var endcapMidColor: Color {
        switch tone {
        case .blue:
            Color(#colorLiteral(red: 0.3215686275, green: 0.4588235294, blue: 0.7725490196, alpha: 0.52)) // #5275C5
        case .red:
            Color(#colorLiteral(red: 0.7725490196, green: 0.3215686275, blue: 0.4588235294, alpha: 0.52)) // #C55275
        case .green:
            Color(#colorLiteral(red: 0.337254902, green: 0.6392156863, blue: 0.3568627451, alpha: 0.50))
        case .disabled:
            Color(#colorLiteral(red: 0.55, green: 0.55, blue: 0.55, alpha: 0.25))
        }
    }

    private var bottomGlowColor: Color {
        switch tone {
        case .blue:
            Color(#colorLiteral(red: 0.8039215686, green: 0.9254901961, blue: 1, alpha: 0.78)) // #CDECFF
        case .red:
            Color(#colorLiteral(red: 1, green: 0.8156862745, blue: 0.9294117647, alpha: 0.78)) // #FFD0ED
        case .green:
            Color(#colorLiteral(red: 0.8745098039, green: 0.9529411765, blue: 0.8156862745, alpha: 0.78))
        case .disabled:
            Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.25))
        }
    }

    private var borderStops: [Gradient.Stop] {
        switch style {
        case .bar:
            barBorderStops
        case .thumb:
            thumbBorderStops
        }
    }

    private var barBorderStops: [Gradient.Stop] {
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
        case .disabled:
            return [
                .init(color: Color(#colorLiteral(red: 0.56, green: 0.56, blue: 0.56, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.70, green: 0.70, blue: 0.70, alpha: 1)), location: 1.00),
            ]
        }
    }

    private var thumbBorderStops: [Gradient.Stop] {
        switch tone {
        case .blue:
            return [
                .init(color: Color(#colorLiteral(red: 0.2117647059, green: 0.3294117647, blue: 0.6509803922, alpha: 1)), location: 0.00), // #3654A6
                .init(color: Color(#colorLiteral(red: 0.2705882353, green: 0.4117647059, blue: 0.7254901961, alpha: 1)), location: 0.50), // #4569B9
                .init(color: Color(#colorLiteral(red: 0.2862745098, green: 0.3960784314, blue: 0.6156862745, alpha: 1)), location: 1.00), // #49659D
            ]
        case .red:
            return [
                .init(color: Color(#colorLiteral(red: 0.6509803922, green: 0.2117647059, blue: 0.3294117647, alpha: 1)), location: 0.00), // #A63654
                .init(color: Color(#colorLiteral(red: 0.7254901961, green: 0.2705882353, blue: 0.4117647059, alpha: 1)), location: 0.50), // #B94569
                .init(color: Color(#colorLiteral(red: 0.6156862745, green: 0.2862745098, blue: 0.3960784314, alpha: 1)), location: 1.00), // #9D4965
            ]
        case .green:
            return [
                .init(color: Color(#colorLiteral(red: 0.2705882353, green: 0.5176470588, blue: 0.2941176471, alpha: 1)), location: 0.00), // #45844B
                .init(color: Color(#colorLiteral(red: 0.3450980392, green: 0.568627451, blue: 0.368627451, alpha: 1)), location: 0.50), // #58915E
                .init(color: Color(#colorLiteral(red: 0.31, green: 0.52, blue: 0.33, alpha: 1)), location: 1.00), // #4F8554
            ]
        case .disabled:
            return [
                .init(color: Color(#colorLiteral(red: 0.52, green: 0.52, blue: 0.52, alpha: 1)), location: 0.00),
                .init(color: Color(#colorLiteral(red: 0.58, green: 0.58, blue: 0.58, alpha: 1)), location: 1.00),
            ]
        }
    }

    @ViewBuilder
    private func endcapOverlay(capLength: CGFloat) -> some View {
        switch axis {
        case .horizontal:
            HStack(spacing: 0) {
                LinearGradient(
                    colors: [endcapDeepColor, endcapMidColor, .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: capLength)

                Spacer(minLength: 0)

                LinearGradient(
                    colors: [.clear, endcapMidColor, endcapDeepColor],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: capLength)
            }
        case .vertical:
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [endcapDeepColor, endcapMidColor, .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: capLength)

                Spacer(minLength: 0)

                LinearGradient(
                    colors: [.clear, bottomGlowColor],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: capLength)
            }
        }
    }
}
