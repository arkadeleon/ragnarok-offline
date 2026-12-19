//
//  SelectionHighlight.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct SelectionHighlight: View {
    enum Prominence: String, CaseIterable, Sendable, Hashable {
        case subtle
        case prominent
    }

    var prominence: Prominence
    var cornerRadius: CGFloat

    var body: some View {
        let color = prominence == .prominent ? RagnarokColor.accent : RagnarokColor.selection
        if cornerRadius > 0 {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(color)
        } else {
            Rectangle()
                .fill(color)
        }
    }

    init(
        prominence: Prominence = .subtle,
        cornerRadius: CGFloat = 0
    ) {
        self.prominence = prominence
        self.cornerRadius = cornerRadius
    }
}
