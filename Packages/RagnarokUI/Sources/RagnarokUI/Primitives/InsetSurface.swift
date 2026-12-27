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

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Rectangle()
            .fill(isEnabled ? backgroundColor : disabledBackgroundColor)
            .overlay {
                Rectangle()
                    .strokeBorder(
                        isFocused && isEnabled ? RagnarokColor.borderAccent : RagnarokColor.border,
                        lineWidth: RagnarokMetrics.borderWidth
                    )
            }
    }

    private var disabledBackgroundColor: Color {
        Color(#colorLiteral(red: 0.9019607843, green: 0.9019607843, blue: 0.9019607843, alpha: 1)) // #E6E6E6
    }
}
