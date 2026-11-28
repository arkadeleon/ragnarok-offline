//
//  StealEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Gravity-bouncing steal sparkle sprites.
@MainActor
public final class StealEffect: ParticleEffect {
    private struct Spark {
        let particle: SpriteParticle
        var velocity: SIMD3<Float>
    }

    private var sparks: [Spark] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 50
        sparks.removeAll()

        let sprPath = K2L("이팩트\\particle7.spr")
        let actPath = K2L("이팩트\\particle7.act")
        for _ in 0..<6 {
            let particle = SpriteParticle(position: SIMD3<Float>(position.x, position.y - 8.0, position.z))
            particle.setSprite(sprPath)
            particle.setAction(actPath)
            particle.alpha = 255
            let velocity = SIMD3<Float>(
                Float.random(in: -0.6...0.6),
                -Float.random(in: 0.8...1.6),
                Float.random(in: -0.6...0.6)
            )
            sparks.append(Spark(particle: particle, velocity: velocity))
        }
    }

    public override func close() {
        sparks.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in sparks.indices {
            sparks[index].velocity.y += 0.08
            sparks[index].particle.position += sparks[index].velocity
            sparks[index].particle.alpha = UInt8(max(Int(sparks[index].particle.alpha) - 5, 0))
            sparks[index].particle.elapsedFrames += 1
            sparks[index].particle.advanceFrame(assets: context.assets)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for spark in sparks where spark.particle.alpha > 0 {
            spark.particle.render(into: &collector, assets: assets)
        }
    }
}
