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

    var prominence: Prominence = .subtle
    var cornerRadius: CGFloat = 0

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
}
