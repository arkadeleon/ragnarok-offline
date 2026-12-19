//
//  RagnarokDivider.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

public struct RagnarokDivider: View {
    public var axis: Axis
    public var color: Color

    public var body: some View {
        switch axis {
        case .horizontal:
            color
                .frame(height: RagnarokMetrics.borderWidth)
                .frame(maxWidth: .infinity)
        case .vertical:
            color
                .frame(width: RagnarokMetrics.borderWidth)
                .frame(maxHeight: .infinity)
        }
    }

    public init(
        axis: Axis = .horizontal,
        color: Color = RagnarokColor.border
    ) {
        self.axis = axis
        self.color = color
    }
}
