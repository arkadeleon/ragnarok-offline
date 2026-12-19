//
//  ResizeGrip.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/18.
//

import SwiftUI

struct ResizeGrip: View {
    var size: CGFloat

    var body: some View {
        ZStack {
            ResizeGripShape()
                .stroke(RagnarokColor.surface, style: StrokeStyle(lineWidth: 1, lineCap: .square))
                .offset(x: 1, y: 1)
            ResizeGripShape()
                .stroke(
                    Color(#colorLiteral(red: 0.4862745098, green: 0.537254902, blue: 0.6431372549, alpha: 1)),
                    style: StrokeStyle(lineWidth: 1, lineCap: .square)
                )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    init(size: CGFloat = 11) {
        self.size = size
    }
}

private struct ResizeGripShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let offsets: [CGFloat] = [0.22, 0.52, 0.82]
        for fraction in offsets {
            let start = CGPoint(x: rect.minX + rect.width * fraction, y: rect.maxY)
            let end = CGPoint(x: rect.maxX, y: rect.minY + rect.height * fraction)
            path.move(to: start)
            path.addLine(to: end)
        }
        return path
    }
}
