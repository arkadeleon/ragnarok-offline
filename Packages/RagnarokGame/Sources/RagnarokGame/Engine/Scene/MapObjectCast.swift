//
//  MapObjectCast.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/27.
//

import Foundation
import RagnarokRendering

struct MapObjectCast {
    let durationTicks: Int
    private(set) var elapsedTicks: Int = 0

    var progress: Float {
        guard durationTicks > 0 else {
            return 1
        }
        return min(max(Float(elapsedTicks) / Float(durationTicks), 0), 1)
    }

    var isFinished: Bool {
        elapsedTicks >= durationTicks
    }

    init(duration: TimeInterval) {
        self.durationTicks = max(0, Int((duration * FrameTimer.defaultTickRate).rounded()))
    }

    mutating func tick() {
        elapsedTicks += 1
    }
}
