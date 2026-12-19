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
