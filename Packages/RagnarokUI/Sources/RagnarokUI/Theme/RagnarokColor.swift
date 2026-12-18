//
//  RagnarokColor.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

public enum RagnarokColor {

    // MARK: - Surfaces

    public static let surface = Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1))
    public static let surfaceSubtle = Color(#colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1))
    public static let surfaceTranslucent = Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.55))

    // MARK: - Borders

    public static let border = Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1))
    public static let borderAccent = Color(#colorLiteral(red: 0.5411764706, green: 0.6117647059, blue: 0.7882352941, alpha: 1))

    // MARK: - Text

    public static let textPrimary = Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1))
    public static let textAccent = Color(#colorLiteral(red: 0.1568627451, green: 0.2352941176, blue: 0.3960784314, alpha: 1))
    public static let textSecondary = Color(#colorLiteral(red: 0.368627451, green: 0.4078431373, blue: 0.4784313725, alpha: 1))
    public static let textDisabled = Color(#colorLiteral(red: 0.5490196078, green: 0.5490196078, blue: 0.5490196078, alpha: 1))

    // MARK: - Accent & Selection

    public static let accent = Color(#colorLiteral(red: 0.5921568627, green: 0.7137254902, blue: 0.9568627451, alpha: 1))
    public static let selection = Color(#colorLiteral(red: 0.8039215686, green: 0.8784313725, blue: 1, alpha: 1))

    // MARK: - Status

    public static let positive = Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1))
    public static let danger = Color(#colorLiteral(red: 0.8705882353, green: 0.5764705882, blue: 0.6705882353, alpha: 1))
}

public extension ShapeStyle where Self == Color {
    static var ragnarokSurface: Color {
        RagnarokColor.surface
    }

    static var ragnarokSurfaceSubtle: Color {
        RagnarokColor.surfaceSubtle
    }

    static var ragnarokSurfaceTranslucent: Color {
        RagnarokColor.surfaceTranslucent
    }

    static var ragnarokBorder: Color {
        RagnarokColor.border
    }

    static var ragnarokBorderAccent: Color {
        RagnarokColor.borderAccent
    }

    static var ragnarokTextPrimary: Color {
        RagnarokColor.textPrimary
    }

    static var ragnarokTextAccent: Color {
        RagnarokColor.textAccent
    }

    static var ragnarokTextSecondary: Color {
        RagnarokColor.textSecondary
    }

    static var ragnarokTextDisabled: Color {
        RagnarokColor.textDisabled
    }

    static var ragnarokAccent: Color {
        RagnarokColor.accent
    }

    static var ragnarokSelection: Color {
        RagnarokColor.selection
    }

    static var ragnarokPositive: Color {
        RagnarokColor.positive
    }

    static var ragnarokDanger: Color {
        RagnarokColor.danger
    }
}

// MARK: - Internal Material Palettes

enum RagnarokMaterialColor {
    // Classic 16-row ice-blue water ripple from titlebar_mid.bmp
    static let titleBarStops: [Color] = [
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
    static let titleBarDivider = Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1))
    static let titleBarShadow = Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1))

    // Gel crease border colors from btn_out_mid.bmp
    static let gelBorderTop = Color(#colorLiteral(red: 0.662745098, green: 0.662745098, blue: 0.662745098, alpha: 1))
    static let gelBorderBottom = Color(#colorLiteral(red: 0.431372549, green: 0.431372549, blue: 0.431372549, alpha: 1))

    // 25% optical horizon crease gel stops
    static let gelSilverStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.8705882353, blue: 0.8705882353, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.9411764706, green: 0.9411764706, blue: 0.9411764706, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.8588235294, green: 0.8588235294, blue: 0.8588235294, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.9058823529, green: 0.9058823529, blue: 0.9058823529, alpha: 1)), location: 0.30),
        .init(color: Color(#colorLiteral(red: 0.9960784314, green: 0.9960784314, blue: 0.9960784314, alpha: 1)), location: 0.78),
        .init(color: Color(#colorLiteral(red: 0.9843137255, green: 0.9843137255, blue: 0.9843137255, alpha: 1)), location: 1.00),
    ]

    static let gelIceBlueStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.7764705882, green: 0.8039215686, blue: 0.8588235294, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.737254902, green: 0.8, blue: 0.9176470588, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.6431372549, green: 0.7098039216, blue: 0.8352941176, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.662745098, green: 0.737254902, blue: 0.8784313725, alpha: 1)), location: 0.30),
        .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.8117647059, blue: 0.9725490196, alpha: 1)), location: 0.78),
        .init(color: Color(#colorLiteral(red: 0.8549019608, green: 0.8941176471, blue: 0.968627451, alpha: 1)), location: 1.00),
    ]

    static let gelDisabledStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.8039215686, green: 0.8039215686, blue: 0.8039215686, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.7921568627, green: 0.7921568627, blue: 0.7921568627, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.7058823529, green: 0.7058823529, blue: 0.7058823529, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.7294117647, blue: 0.7294117647, alpha: 1)), location: 0.30),
        .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.8235294118, blue: 0.8235294118, alpha: 1)), location: 0.78),
        .init(color: Color(#colorLiteral(red: 0.8862745098, green: 0.8862745098, blue: 0.8862745098, alpha: 1)), location: 1.00),
    ]

    static let gelBlueStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.3607843137, green: 0.4117647059, blue: 0.6666666667, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.7294117647, green: 0.7882352941, blue: 0.9137254902, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.6, green: 0.6823529412, blue: 0.8745098039, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.6078431373, green: 0.7058823529, blue: 0.9137254902, alpha: 1)), location: 0.35),
        .init(color: Color(#colorLiteral(red: 0.6980392157, green: 0.7882352941, blue: 0.9803921569, alpha: 1)), location: 0.75),
        .init(color: Color(#colorLiteral(red: 0.8235294118, green: 0.9411764706, blue: 1, alpha: 1)), location: 1.00),
    ]

    static let gelRedStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.6431372549, green: 0.3411764706, blue: 0.3921568627, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.9098039216, green: 0.7058823529, blue: 0.768627451, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.8705882353, green: 0.5764705882, blue: 0.6705882353, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.9098039216, green: 0.5843137255, blue: 0.6901960784, alpha: 1)), location: 0.35),
        .init(color: Color(#colorLiteral(red: 0.9803921569, green: 0.6823529412, blue: 0.7764705882, alpha: 1)), location: 0.75),
        .init(color: Color(#colorLiteral(red: 1, green: 0.8156862745, blue: 0.9294117647, alpha: 1)), location: 1.00),
    ]

    static let gelGreenStops: [Gradient.Stop] = [
        .init(color: Color(#colorLiteral(red: 0.2901960784, green: 0.5568627451, blue: 0.3294117647, alpha: 1)), location: 0.00),
        .init(color: Color(#colorLiteral(red: 0.6588235294, green: 0.8784313725, blue: 0.6862745098, alpha: 1)), location: 0.22),
        .init(color: Color(#colorLiteral(red: 0.4549019608, green: 0.7764705882, blue: 0.4941176471, alpha: 1)), location: 0.25),
        .init(color: Color(#colorLiteral(red: 0.5176470588, green: 0.831372549, blue: 0.5529411765, alpha: 1)), location: 0.35),
        .init(color: Color(#colorLiteral(red: 0.6901960784, green: 0.9411764706, blue: 0.7137254902, alpha: 1)), location: 0.75),
        .init(color: Color(#colorLiteral(red: 0.8392156863, green: 0.9882352941, blue: 0.8470588235, alpha: 1)), location: 1.00),
    ]

    // Gauge capsule recessed track from gze_bg_mid.bmp
    static let gaugeTrackBorder = Color(#colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.5019607843, alpha: 1))
    static let gaugeTrackStops: [Color] = [
        Color(#colorLiteral(red: 0.6274509804, green: 0.6274509804, blue: 0.6431372549, alpha: 1)),
        Color(#colorLiteral(red: 0.7529411765, green: 0.7529411765, blue: 0.7529411765, alpha: 1)),
        Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1)),
    ]

    // Scrollbar track & cylindrical thumb from scroll0mid.bmp / scroll0bar_mid.bmp
    static let scrollbarTrack = Color(#colorLiteral(red: 0.8431372549, green: 0.8588235294, blue: 0.8745098039, alpha: 1))
    static let scrollbarTrackLeadingEdge = Color(#colorLiteral(red: 0.7450980392, green: 0.7647058824, blue: 0.7843137255, alpha: 1))
    static let scrollbarTrackTrailingEdge = Color(#colorLiteral(red: 0.368627451, green: 0.3725490196, blue: 0.3803921569, alpha: 1))
    static let scrollbarThumbStops: [Color] = [
        Color(#colorLiteral(red: 0.2705882353, green: 0.4117647059, blue: 0.7254901961, alpha: 1)),
        Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)),
        Color(#colorLiteral(red: 0.5843137255, green: 0.6901960784, blue: 0.9098039216, alpha: 1)),
        Color(#colorLiteral(red: 0.4980392157, green: 0.6156862745, blue: 0.8705882353, alpha: 1)),
        Color(#colorLiteral(red: 0.2705882353, green: 0.4117647059, blue: 0.7254901961, alpha: 1)),
    ]

    // Slider track & glossy capsule thumb from scrollbar.bmp / scroll_bar.bmp
    static let sliderTrack = Color(#colorLiteral(red: 0.1607843137, green: 0.2901960784, blue: 0.5411764706, alpha: 1))
    static let sliderTrackHighlight = Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1))
    static let sliderThumbBorderLeading = Color(#colorLiteral(red: 0.2549019608, green: 0.431372549, blue: 0.7843137255, alpha: 1))
    static let sliderThumbBorderTrailing = Color(#colorLiteral(red: 0.0352941176, green: 0.137254902, blue: 0.3529411765, alpha: 1))
    static let sliderThumbStops: [Color] = [
        Color(#colorLiteral(red: 0.2901960784, green: 0.5176470588, blue: 0.7882352941, alpha: 1)),
        Color(#colorLiteral(red: 0.6, green: 0.7647058824, blue: 0.9019607843, alpha: 1)),
        Color(#colorLiteral(red: 0.9294117647, green: 0.968627451, blue: 0.9843137255, alpha: 1)),
        Color(#colorLiteral(red: 0.9803921569, green: 0.9882352941, blue: 0.9960784314, alpha: 1)),
    ]

    // Specialized surfaces
    static let dropdownSurface = Color(#colorLiteral(red: 0.9450980392, green: 0.9607843137, blue: 0.9882352941, alpha: 1))
    static let slotInnerShadow = Color(#colorLiteral(red: 0.8, green: 0.831372549, blue: 0.8941176471, alpha: 1))
    static let balloonSurface = Color(#colorLiteral(red: 0.5254901961, green: 0.6117647059, blue: 0.8117647059, alpha: 1))
    static let tooltipSurface = Color(#colorLiteral(red: 0.9058823529, green: 0.9058823529, blue: 0.937254902, alpha: 1))
    static let tooltipBorder = Color(#colorLiteral(red: 0.7215686275, green: 0.7215686275, blue: 0.937254902, alpha: 1))
    static let orbHighlight = Color(#colorLiteral(red: 0.9294117647, green: 0.9607843137, blue: 1, alpha: 1))
    static let orbCore = Color(#colorLiteral(red: 0.4980392157, green: 0.6352941176, blue: 0.9098039216, alpha: 1))
    static let orbRim = Color(#colorLiteral(red: 0.2392156863, green: 0.3568627451, blue: 0.6196078431, alpha: 1))
}
