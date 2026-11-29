//
//  SpriteMableEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Three bobbing and orbiting Doram sprite marbles (`ef_spritemable`).
@MainActor
public final class SpriteMableEffect: ParticleEffect {
    private struct Marble {
        let particle: SpriteParticle
        var yaw: Float
        var bob: Float
    }

    private var marbles: [Marble] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        marbles.removeAll()

        let paths: [(String, String)] = [
            (K2L("이팩트\\su_spritemable\\su_spritemable_green.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_green.act")),
            (K2L("이팩트\\su_spritemable\\su_spritemable_red.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_red.act")),
            (K2L("이팩트\\su_spritemable\\su_spritemable_blue.spr"), K2L("이팩트\\su_spritemable\\su_spritemable_blue.act")),
        ]

        for (index, pair) in paths.enumerated() {
            let particle = SpriteParticle(position: position, renderOptions: 1)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = 0.3
            particle.alpha = 200
            particle.loopMode = .manual
            particle.setSprite(pair.0)
            particle.setAction(pair.1)
            marbles.append(Marble(particle: particle, yaw: Float(index) * 2.0943947, bob: 0.0))
        }
    }

    public override func close() {
        marbles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let cameraYaw = context.world.cameraYawDegrees
        for index in marbles.indices {
            marbles[index].yaw += 0.02
            marbles[index].bob += 0.05

            let yaw = marbles[index].yaw
            let bob = marbles[index].bob
            let particle = marbles[index].particle
            particle.position = SIMD3<Float>(
                position.x + sinf(yaw) * 6.0,
                position.y + sinf(bob) * 3.0 - 6.0,
                position.z + cosf(yaw) * 6.0
            )

            var angle = Int(Float(Int(yaw / EffectSpace.clientPi * 180.0) % 360) - cameraYaw)
            if angle < 0 {
                angle += 360
            }
            let frameIndex = (angle - 75) / 30
            particle.frame = frameIndex < 0 ? frameIndex + 12 : frameIndex
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for marble in marbles {
            marble.particle.render(into: &collector, assets: assets)
        }
    }
}
