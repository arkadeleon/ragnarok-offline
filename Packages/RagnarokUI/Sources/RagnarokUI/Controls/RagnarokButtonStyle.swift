//
//  RagnarokButtonStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic cool-toned Ragnarok Online gel button style (`btn_out` / `btn_over` / `btn_press` / `btn_disable`).
public struct RagnarokButtonStyle: ButtonStyle {
    public enum Variant: Sendable, Hashable {
        /// Standard flexible-width button.
        case standard
        /// Compact dialog/toolbar button constrained only by `minWidth` to prevent label truncation.
        case compact
    }

    let variant: Variant

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokButtonBody(configuration: configuration, variant: variant)
    }

    public init(variant: Variant = .standard) {
        self.variant = variant
    }
}

extension ButtonStyle where Self == RagnarokButtonStyle {
    /// Standard Ragnarok Online gel button style.
    public static var ragnarok: RagnarokButtonStyle {
        RagnarokButtonStyle(variant: .standard)
    }

    /// Compact Ragnarok Online gel button style (`minWidth` only, never truncates labels).
    public static var ragnarokCompact: RagnarokButtonStyle {
        RagnarokButtonStyle(variant: .compact)
    }
}

// MARK: - Internal Implementation

private struct RagnarokButtonBody: View {
    var configuration: ButtonStyle.Configuration
    var variant: RagnarokButtonStyle.Variant

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    @State private var isHovering = false

    var body: some View {
        configuration.label
            .font(metrics.font.body)
            .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
            .lineLimit(1)
            .shadow(
                color: configuration.isPressed && isEnabled ? Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.78)) : .clear,
                radius: 0,
                x: -0.5,
                y: -0.5
            )
            .offset(
                x: configuration.isPressed && isEnabled ? 0.5 : 0,
                y: configuration.isPressed && isEnabled ? 0.5 : 0
            )
            .padding(.horizontal, horizontalPadding)
            .frame(minWidth: metrics.buttonMinWidth)
            .frame(height: metrics.buttonHeight)
            .background {
                GelSurface(tone: surfaceTone)
            }
            .contentShape(ChamferedRectangle())
            .onHover { hovering in
                isHovering = hovering
            }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var surfaceTone: GelSurface.Tone {
        if !isEnabled {
            return .disabled
        }
        if configuration.isPressed || isHovering {
            return .iceBlue
        }
        return .silver
    }

    private var horizontalPadding: CGFloat {
        switch variant {
        case .standard:
            metrics.isLarge ? 14 : 10
        case .compact:
            metrics.isLarge ? 10 : 7
        }
    }
}
