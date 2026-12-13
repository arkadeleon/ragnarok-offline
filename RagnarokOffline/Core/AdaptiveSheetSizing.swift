//
//  AdaptiveSheetSizing.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/13.
//

import SwiftUI

extension View {
    @ViewBuilder func adaptiveSheetSizing() -> some View {
        #if os(macOS)
        self.frame(width: 480, height: 520)
        #else
        self.presentationSizing(.form)
        #endif
    }
}
