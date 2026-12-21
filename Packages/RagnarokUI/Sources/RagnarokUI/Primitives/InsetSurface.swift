//
//  InsetSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct InsetSurface: View {
    var isFocused: Bool = false
    var backgroundColor: Color = RagnarokColor.surfaceSubtle

    var body: some View {
        Rectangle()
            .fill(backgroundColor)
            .overlay {
                Rectangle().strokeBorder(
                    isFocused ? RagnarokColor.borderAccent : RagnarokColor.border,
                    lineWidth: RagnarokMetrics.borderWidth
                )
            }
    }
}
