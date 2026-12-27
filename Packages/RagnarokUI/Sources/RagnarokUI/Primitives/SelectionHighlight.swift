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
    var chamfer: CGFloat = 0

    var body: some View {
        let color = prominence == .prominent ? RagnarokColor.accent : RagnarokColor.selection
        if chamfer > 0 {
            ChamferedRectangle(chamfer: chamfer)
                .fill(color)
        } else {
            Rectangle()
                .fill(color)
        }
    }
}
