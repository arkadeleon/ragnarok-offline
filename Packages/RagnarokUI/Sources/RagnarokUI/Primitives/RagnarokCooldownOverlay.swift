//
//  RagnarokCooldownOverlay.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Classic 8-segment rectangular sweep overlay for skill and item cooldowns.
///
/// Mirrors the original Ragnarok Online 8-edge rectangular fan (`CooldownDrawing.cpp`),
/// sweeping clockwise from top-center along the 8 perimeter half-edges.
public struct RagnarokCooldownOverlay: View {
    public enum Direction: Sendable, Hashable {
        /// Starts fully covered and clears clockwise as `progress` advances from `0` to `1`.
        case clockwiseClear
        /// Starts empty and fills clockwise as `progress` advances from `0` to `1`.
        case clockwiseFill
    }

    var progress: Double
    var direction: Direction
    var tint: Color?

    public var body: some View {
        CooldownSweepShape(progress: progress, direction: direction)
            .fill(fillColor)
            .allowsHitTesting(false)
    }

    private var fillColor: Color {
        if let tint {
            return tint
        }
        switch direction {
        case .clockwiseClear:
            return Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.667))
        case .clockwiseFill:
            return Color(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0.667))
        }
    }

    public init(
        progress: Double,
        direction: Direction = .clockwiseClear,
        tint: Color? = nil
    ) {
        self.progress = progress
        self.direction = direction
        self.tint = tint
    }
}

struct CooldownSweepShape: Shape {
    var progress: Double
    var direction: RagnarokCooldownOverlay.Direction

    var animatableData: Double {
        get {
            progress
        }
        set {
            progress = newValue
        }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = min(max(progress, 0), 1)

        switch direction {
        case .clockwiseClear:
            if clamped <= 0 {
                return Path(rect)
            }
            if clamped >= 1 {
                return Path()
            }
        case .clockwiseFill:
            if clamped <= 0 {
                return Path()
            }
            if clamped >= 1 {
                return Path(rect)
            }
        }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let waypoints: [CGPoint] = [
            CGPoint(x: rect.midX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.midY),
            CGPoint(x: rect.maxX, y: rect.maxY),
            CGPoint(x: rect.midX, y: rect.maxY),
            CGPoint(x: rect.minX, y: rect.maxY),
            CGPoint(x: rect.minX, y: rect.midY),
            CGPoint(x: rect.minX, y: rect.minY),
            CGPoint(x: rect.midX, y: rect.minY),
        ]

        let totalAngle = clamped * 360.0
        let segment = min(Int(totalAngle / 45.0), 7)
        let localRadians = (totalAngle - Double(segment) * 45.0) * .pi / 180.0
        let factor = CGFloat(tan(localRadians))

        let start = waypoints[segment]
        let end = waypoints[segment + 1]
        let sweepPoint = CGPoint(
            x: start.x + (end.x - start.x) * factor,
            y: start.y + (end.y - start.y) * factor
        )

        var path = Path()
        path.move(to: center)

        switch direction {
        case .clockwiseClear:
            path.addLine(to: sweepPoint)
            for index in (segment + 1)...8 {
                path.addLine(to: waypoints[index])
            }
        case .clockwiseFill:
            for index in 0...segment {
                path.addLine(to: waypoints[index])
            }
            path.addLine(to: sweepPoint)
        }

        path.closeSubpath()
        return path
    }
}
