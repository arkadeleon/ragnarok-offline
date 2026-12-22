//
//  RagnarokGaugeStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online horizontal capsule gauge style (`gze_bg_*`, `gzeblue_*`, `gzered_*`).
public struct RagnarokGaugeStyle: GaugeStyle {
    public enum Tone: Sendable, Hashable {
        /// Classic ice-blue gel (`gzeblue`).
        case blue
        /// Classic rose-red gel (`gzered`).
        case red
        /// Classic mint-green gel.
        case green
    }

    var tone: Tone

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokGaugeBody(configuration: configuration, tone: tone)
    }

    public init(tone: Tone = .blue) {
        self.tone = tone
    }
}

extension GaugeStyle where Self == RagnarokGaugeStyle {
    /// Classic Ragnarok Online ice-blue capsule gauge style.
    public static var ragnarok: RagnarokGaugeStyle {
        RagnarokGaugeStyle(tone: .blue)
    }

    /// Classic Ragnarok Online capsule gauge style with an explicit tone.
    public static func ragnarok(tone: RagnarokGaugeStyle.Tone) -> RagnarokGaugeStyle {
        RagnarokGaugeStyle(tone: tone)
    }
}

// MARK: - Internal Implementation

private struct RagnarokGaugeBody: View {
    var configuration: GaugeStyleConfiguration
    var tone: RagnarokGaugeStyle.Tone

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                configuration.label
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextAccent : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .padding(.bottom, metrics.isLarge ? 4 : 2)

                Spacer(minLength: 0)

                configuration.currentValueLabel
                    .font(metrics.font.numeric)
                    .foregroundStyle(isEnabled ? .ragnarokTextPrimary : .ragnarokTextDisabled)
                    .lineLimit(1)
                    .padding(.bottom, metrics.isLarge ? 4 : 2)
            }

            HStack(spacing: 6) {
                configuration.minimumValueLabel
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextSecondary : .ragnarokTextDisabled)

                CapsuleBarView(
                    value: clampedValue,
                    tone: tone,
                    isEnabled: isEnabled,
                    height: metrics.gaugeHeight
                )

                configuration.maximumValueLabel
                    .font(metrics.font.caption)
                    .foregroundStyle(isEnabled ? .ragnarokTextSecondary : .ragnarokTextDisabled)
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }

    private var clampedValue: Double {
        min(max(configuration.value, 0), 1)
    }
}
