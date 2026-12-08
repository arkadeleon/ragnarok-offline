//
//  AdaptiveGlassButtonStyle.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/5/18.
//

import SwiftUI

extension View {
    @ViewBuilder func adaptiveGlassButtonStyle(prominent: Bool) -> some View {
        #if os(visionOS)
        if prominent {
            self.buttonStyle(.borderedProminent)
                .controlSize(.extraLarge)
        } else {
            self.buttonStyle(.bordered)
                .controlSize(.extraLarge)
        }
        #else
        if #available(iOS 26.0, macOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
                    .controlSize(.extraLarge)
            } else {
                self.buttonStyle(.glass)
                    .controlSize(.extraLarge)
            }
        } else {
            if prominent {
                self.buttonStyle(.borderedProminent)
                    .controlSize(.extraLarge)
            } else {
                self.buttonStyle(.bordered)
                    .controlSize(.extraLarge)
            }
        }
        #endif
    }
}
