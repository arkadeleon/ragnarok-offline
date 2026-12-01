//
//  WorldEffectMaker.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/30.
//

import Foundation
import RagnarokRenderAssets
import simd

/// Periodically spawns a world effect when the viewer is within range.
public struct WorldEffectMaker: Sendable {
    public static let activationRange: Float = 130.0

    public let effectID: EffectID
    public let worldPosition: SIMD3<Float>
    public let effectPosition: SIMD3<Float>
    public let parameters: [Float]

    public private(set) var spawnInterval: Int
    public private(set) var elapsedFrames: Int

    public init(worldEffect: WorldEffect) {
        let effectID = EffectID(rawValue: worldEffect.effectID)
        let delay = worldEffect.delay

        self.effectID = effectID
        self.worldPosition = worldEffect.position
        self.effectPosition = EffectSpace.toEffectPosition(worldEffect.position)
        self.parameters = [
            worldEffect.parameters.x,
            worldEffect.parameters.y,
            worldEffect.parameters.z,
            worldEffect.parameters.w,
        ]

        if effectID != .ef_firefly {
            let randomOffset = Int.random(in: 0..<24)
            self.spawnInterval = max(0, Int(delay))
            self.elapsedFrames = max(0, Int(delay - Float(randomOffset)))
        } else {
            let jitterRange = Int(delay / 10.0)
            let jitter = jitterRange > 0 ? Int.random(in: 0..<jitterRange) : 0
            self.spawnInterval = max(0, Int(Float(jitter) + delay - delay / 20.0))

            let initialRange = Int(delay + 1.0)
            self.elapsedFrames = initialRange > 0 ? Int.random(in: 0..<initialRange) : 0
        }
    }

    @MainActor
    mutating func tick(world: any EffectWorldContext) -> EffectSpawnRequest? {
        var request: EffectSpawnRequest?
        if world.isWithinRange(ofEffectPosition: effectPosition, maxDistance: Self.activationRange),
           elapsedFrames >= spawnInterval {
            elapsedFrames = 0
            request = EffectSpawnRequest(
                effectID: effectID,
                worldPosition: worldPosition,
                parameters: parameters
            )
        }

        elapsedFrames += 1
        return request
    }
}
