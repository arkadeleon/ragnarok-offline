//
//  RagnarokProgressViewStyle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/21.
//

import SwiftUI

/// Classic Ragnarok Online ice-blue gel capsule progress bar style.
public struct RagnarokProgressViewStyle: ProgressViewStyle {
    public init() {
    }

    public func makeBody(configuration: Configuration) -> some View {
        RagnarokProgressViewBody(configuration: configuration)
    }
}

extension ProgressViewStyle where Self == RagnarokProgressViewStyle {
    /// Classic Ragnarok Online ice-blue gel capsule progress bar style.
    public static var ragnarok: RagnarokProgressViewStyle {
        RagnarokProgressViewStyle()
    }
}

// MARK: - Internal Implementation

private struct RagnarokProgressViewBody: View {
    var configuration: ProgressViewStyleConfiguration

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

            if let fractionCompleted = configuration.fractionCompleted {
                CapsuleBarView(
                    value: min(max(fractionCompleted, 0), 1),
                    tone: .blue,
                    isEnabled: isEnabled,
                    height: metrics.progressHeight
                )
            } else {
                BarberPoleCapsuleBarView(
                    isEnabled: isEnabled,
                    height: metrics.progressHeight
                )
            }
        }
    }

    private var metrics: RagnarokMetrics {
        RagnarokMetrics(controlSize: controlSize)
    }
}
