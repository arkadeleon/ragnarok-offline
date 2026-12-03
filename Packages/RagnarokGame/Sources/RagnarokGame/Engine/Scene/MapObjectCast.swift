//
//  MapObjectCast.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/27.
//

import Foundation
import RagnarokRendering

struct MapObjectCast {
    let totalTicks: Int
    private(set) var elapsedTicks: Int = 0

    var progress: Float {
        guard totalTicks > 0 else {
            return 1
        }
        return min(max(Float(elapsedTicks) / Float(totalTicks), 0), 1)
    }

    var isFinished: Bool {
        elapsedTicks >= totalTicks
    }

    init(duration: TimeInterval) {
        self.totalTicks = max(0, Int((duration * FrameTimer.defaultTickRate).rounded()))
    }

    mutating func tick() {
        elapsedTicks += 1
    }
}
