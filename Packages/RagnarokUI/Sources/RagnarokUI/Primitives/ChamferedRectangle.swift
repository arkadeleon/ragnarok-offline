//
//  ChamferedRectangle.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

struct ChamferedCorners: OptionSet, Sendable, Hashable {
    static let topLeading = ChamferedCorners(rawValue: 1 << 0)
    static let topTrailing = ChamferedCorners(rawValue: 1 << 1)
    static let bottomTrailing = ChamferedCorners(rawValue: 1 << 2)
    static let bottomLeading = ChamferedCorners(rawValue: 1 << 3)

    static let leading: ChamferedCorners = [.topLeading, .bottomLeading]
    static let trailing: ChamferedCorners = [.topTrailing, .bottomTrailing]
    static let top: ChamferedCorners = [.topLeading, .topTrailing]
    static let bottom: ChamferedCorners = [.bottomLeading, .bottomTrailing]
    static let all: ChamferedCorners = [.topLeading, .topTrailing, .bottomTrailing, .bottomLeading]

    let rawValue: UInt8
}

struct ChamferedRectangle: InsettableShape {
    var chamfer: CGFloat = RagnarokMetrics.controlCornerRadius
    var corners: ChamferedCorners = .all
    var insetAmount: CGFloat = 0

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
        let topLeading = corners.contains(.topLeading) ? cut : 0
        let topTrailing = corners.contains(.topTrailing) ? cut : 0
        let bottomTrailing = corners.contains(.bottomTrailing) ? cut : 0
        let bottomLeading = corners.contains(.bottomLeading) ? cut : 0

        var path = Path()
        path.move(to: CGPoint(x: insetRect.minX + topLeading, y: insetRect.minY))
        path.addLine(to: CGPoint(x: insetRect.maxX - topTrailing, y: insetRect.minY))
        if topTrailing > 0 {
            path.addLine(to: CGPoint(x: insetRect.maxX, y: insetRect.minY + topTrailing))
        }
        path.addLine(to: CGPoint(x: insetRect.maxX, y: insetRect.maxY - bottomTrailing))
        if bottomTrailing > 0 {
            path.addLine(to: CGPoint(x: insetRect.maxX - bottomTrailing, y: insetRect.maxY))
        }
        path.addLine(to: CGPoint(x: insetRect.minX + bottomLeading, y: insetRect.maxY))
        if bottomLeading > 0 {
            path.addLine(to: CGPoint(x: insetRect.minX, y: insetRect.maxY - bottomLeading))
        }
        path.addLine(to: CGPoint(x: insetRect.minX, y: insetRect.minY + topLeading))
        path.closeSubpath()
        return path
    }
}
