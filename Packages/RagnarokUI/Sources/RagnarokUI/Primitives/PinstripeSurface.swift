//
//  PinstripeSurface.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct PinstripeSurface: View {
    var axis: Axis
    var primaryColor: Color
    var stripeColor: Color
    var step: CGFloat

    var body: some View {
        Canvas { context, size in
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .color(primaryColor)
            )

            let stride = step * 2
            var stripes = Path()

            switch axis {
            case .horizontal:
                var y: CGFloat = 0
                while y < size.height {
                    stripes.addRect(CGRect(x: 0, y: y, width: size.width, height: step))
                    y += stride
                }
            case .vertical:
                var x: CGFloat = 0
                while x < size.width {
                    stripes.addRect(CGRect(x: x, y: 0, width: step, height: size.height))
                    x += stride
                }
            }

            context.fill(stripes, with: .color(stripeColor))
        }
    }

    init(
        axis: Axis = .horizontal,
        primaryColor: Color = RagnarokColor.surface,
        stripeColor: Color = RagnarokColor.surfaceSubtle,
        step: CGFloat = RagnarokMetrics.pinstripeStep
    ) {
        self.axis = axis
        self.primaryColor = primaryColor
        self.stripeColor = stripeColor
        self.step = max(1, step)
    }
}
