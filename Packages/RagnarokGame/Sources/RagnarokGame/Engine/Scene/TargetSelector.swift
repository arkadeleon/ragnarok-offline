//
//  TargetSelector.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/10/13.
//

import Foundation
import RagnarokModels
import RagnarokRendering

struct TargetSelector {
    // How far the gem drops at every 100 milliseconds. Between them the drop is interpolated.
    private static let drops: [Float] = [0, 1, 3, 8, 10, 11, 11, 11, 10, 8, 5, 2, 0, 0, 0, 0, 0, 0, 0, 0]
    private static let ticksPerKeyframe: Double = FrameTimer.defaultTickRate * 0.1

    let objectID: GameObjectID

    private var elapsedTicks: Int = 0
    private(set) var gemDrop: Float = 0

    init(objectID: GameObjectID) {
        self.objectID = objectID
    }

    mutating func stepOneTick() {
        elapsedTicks += 1

        let frame = Double(elapsedTicks) / Self.ticksPerKeyframe
        let frameIndex = Int(frame) % Self.drops.count
        let fraction = Float(frame - frame.rounded(.down))
        let current = Self.drops[frameIndex]
        let next = Self.drops[(frameIndex + 1) % Self.drops.count]
        gemDrop = current + (next - current) * fraction
    }
}
