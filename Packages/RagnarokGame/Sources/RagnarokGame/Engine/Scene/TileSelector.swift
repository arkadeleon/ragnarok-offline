//
//  TileSelector.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/23.
//

import Foundation
import RagnarokRendering
import simd

struct TileSelector {
    let position: SIMD2<Int>
    private(set) var remainingTicks: Int

    var isExpired: Bool {
        remainingTicks <= 0
    }

    init(position: SIMD2<Int>, duration: TimeInterval = 0.5) {
        self.position = position
        self.remainingTicks = max(1, Int((duration * FrameTimer.defaultTickRate).rounded()))
    }

    mutating func stepOneTick() {
        remainingTicks -= 1
    }
}
