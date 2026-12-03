//
//  MapObjectDeath.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/22.
//

import Foundation
import RagnarokRendering

struct MapObjectDeath {
    let fadeDurationTicks: Int?

    private(set) var elapsedTicks = 0
    private(set) var opacity: Float = 1

    var isVanished: Bool {
        guard let fadeDurationTicks else {
            return false
        }
        return elapsedTicks >= fadeDurationTicks
    }

    init(fadeDuration: TimeInterval?) {
        self.fadeDurationTicks = fadeDuration.map { max(0, Int(($0 * FrameTimer.defaultTickRate).rounded())) }
    }

    mutating func tick() {
        guard let fadeDurationTicks, fadeDurationTicks > 0 else {
            opacity = 1
            return
        }
        elapsedTicks += 1
        let progress = Float(elapsedTicks) / Float(fadeDurationTicks)
        opacity = 1 - min(max(progress, 0), 1)
    }
}
