//
//  ChamferedRectangle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

struct ChamferedRectangle: InsettableShape {
    var chamfer: CGFloat
    var insetAmount: CGFloat = 0

    init(chamfer: CGFloat = RagnarokMetrics.controlCornerRadius) {
        self.chamfer = chamfer
    }

    func inset(by amount: CGFloat) -> ChamferedRectangle {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard insetRect.width > 0, insetRect.height > 0 else {
            return Path()
        }

        let cut = max(0, min(chamfer - insetAmount * 0.4, min(insetRect.width, insetRect.height) / 2))
        var path = Path()
        path.move(to: CGPoint(x: insetRect.minX + cut, y: insetRect.minY))
        path.addLine(to: CGPoint(x: insetRect.maxX - cut, y: insetRect.minY))
        path.addLine(to: CGPoint(x: insetRect.maxX, y: insetRect.minY + cut))
        path.addLine(to: CGPoint(x: insetRect.maxX, y: insetRect.maxY - cut))
        path.addLine(to: CGPoint(x: insetRect.maxX - cut, y: insetRect.maxY))
        path.addLine(to: CGPoint(x: insetRect.minX + cut, y: insetRect.maxY))
        path.addLine(to: CGPoint(x: insetRect.minX, y: insetRect.maxY - cut))
        path.addLine(to: CGPoint(x: insetRect.minX, y: insetRect.minY + cut))
        path.closeSubpath()
        return path
    }
}
