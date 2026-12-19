//
//  InsetSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct InsetSurface: View {
    var isFocused: Bool
    var cornerRadius: CGFloat
    var backgroundColor: Color

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        shape
            .fill(backgroundColor)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.08)))
                    .frame(height: 1)
                    .padding(.horizontal, 1)
                    .padding(.top, 1)
            }
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(
                    isFocused ? RagnarokColor.borderAccent : RagnarokColor.border,
                    lineWidth: RagnarokMetrics.borderWidth
                )
            }
    }

    init(
        isFocused: Bool = false,
        cornerRadius: CGFloat = RagnarokMetrics.insetCornerRadius,
        backgroundColor: Color = RagnarokColor.surfaceSubtle
    ) {
        self.isFocused = isFocused
        self.cornerRadius = cornerRadius
        self.backgroundColor = backgroundColor
    }
}
