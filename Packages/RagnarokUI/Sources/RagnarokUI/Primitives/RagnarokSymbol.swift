//
//  RagnarokSymbol.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/27.
//

import SwiftUI

/// Classic Ragnarok Online closed geometric vector symbol supporting both `.fill()` and `.stroke()`.
public struct RagnarokSymbol: Shape, Sendable, Hashable {
    public enum Kind: String, Sendable, Hashable, CaseIterable {
        case minus
        case plus
        case triangleUp
        case triangleDown
        case triangleLeft
        case triangleRight
        case upDownTriangles
        case arrowUp
        case arrowDown
        case arrowLeft
        case arrowRight
        case sort
        case pause
        case stop
    }

    public var kind: Kind

    public init(_ kind: Kind) {
        self.kind = kind
    }

    public func path(in rect: CGRect) -> Path {
        switch kind {
        case .minus:
            let thickness = min(rect.width, rect.height) / 3
            return Path(
                CGRect(
                    x: rect.minX,
                    y: rect.midY - thickness / 2,
                    width: rect.width,
                    height: thickness
                )
            )
        case .plus:
            let thickness = min(rect.width, rect.height) / 3
            let (x0, x1, x2, x3) = (rect.minX, rect.midX - thickness / 2, rect.midX + thickness / 2, rect.maxX)
            let (y0, y1, y2, y3) = (rect.minY, rect.midY - thickness / 2, rect.midY + thickness / 2, rect.maxY)
            var path = Path()
            path.move(to: CGPoint(x: x1, y: y0))
            path.addLine(to: CGPoint(x: x2, y: y0))
            path.addLine(to: CGPoint(x: x2, y: y1))
            path.addLine(to: CGPoint(x: x3, y: y1))
            path.addLine(to: CGPoint(x: x3, y: y2))
            path.addLine(to: CGPoint(x: x2, y: y2))
            path.addLine(to: CGPoint(x: x2, y: y3))
            path.addLine(to: CGPoint(x: x1, y: y3))
            path.addLine(to: CGPoint(x: x1, y: y2))
            path.addLine(to: CGPoint(x: x0, y: y2))
            path.addLine(to: CGPoint(x: x0, y: y1))
            path.addLine(to: CGPoint(x: x1, y: y1))
            path.closeSubpath()
            return path
        case .triangleUp:
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .triangleDown:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .triangleLeft:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .triangleRight:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .upDownTriangles:
            let gap = rect.height * 0.22
            let triangleHeight = (rect.height - gap) / 2
            var path = Path()

            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + triangleHeight))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + triangleHeight))
            path.closeSubpath()

            path.move(to: CGPoint(x: rect.minX, y: rect.maxY - triangleHeight))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - triangleHeight))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .arrowUp:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - rect.height / 4))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - rect.height / 4))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .arrowDown:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height / 4))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height / 4))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.closeSubpath()
            return path
        case .arrowLeft:
            var path = Path()
            path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - rect.width / 4, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX - rect.width / 4, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .arrowRight:
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX + rect.width / 4, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX + rect.width / 4, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .sort:
            let gap = max(1.2, rect.width * 0.14)
            let cellWidth = (rect.width - gap) / 2
            let cellHeight = (rect.height - gap) / 2
            var path = Path()
            for row in 0..<2 {
                for col in 0..<2 {
                    let origin = CGPoint(
                        x: rect.minX + CGFloat(col) * (cellWidth + gap),
                        y: rect.minY + CGFloat(row) * (cellHeight + gap)
                    )
                    path.addRect(CGRect(origin: origin, size: CGSize(width: cellWidth, height: cellHeight)))
                }
            }
            return path
        case .pause:
            let insetY = rect.height * 0.12
            let barWidth = rect.width * 0.28
            let gap = rect.width * 0.16
            let startX = rect.midX - barWidth - gap / 2
            var path = Path()
            path.addRect(CGRect(x: startX, y: rect.minY + insetY, width: barWidth, height: rect.height - insetY * 2))
            path.addRect(CGRect(x: startX + barWidth + gap, y: rect.minY + insetY, width: barWidth, height: rect.height - insetY * 2))
            return path
        case .stop:
            return Path(rect)
        }
    }
}
