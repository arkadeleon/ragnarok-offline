//
//  AdaptiveGlassButtonStyle.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/5/18.
//

import SwiftUI

extension View {
    @ViewBuilder func adaptiveGlassButtonStyle(prominent: Bool, size: ControlSize = .extraLarge) -> some View {
        #if os(visionOS)
        if prominent {
            self.buttonStyle(.borderedProminent)
                .controlSize(size)
        } else {
            self.buttonStyle(.bordered)
                .controlSize(size)
        }
        #else
        if #available(iOS 26.0, macOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
                    .controlSize(size)
            } else {
                self.buttonStyle(.glass)
                    .controlSize(size)
            }
        } else {
            if prominent {
                self.buttonStyle(.borderedProminent)
                    .controlSize(size)
            } else {
                self.buttonStyle(.bordered)
                    .controlSize(size)
            }
        }
        #endif
    }
}
