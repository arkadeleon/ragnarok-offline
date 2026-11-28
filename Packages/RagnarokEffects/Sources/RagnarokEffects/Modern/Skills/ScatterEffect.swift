//
//  ScatterEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Drifting cherry-blossom petal scatter burst (`ef_ko_huumaranka`).
@MainActor
public final class ScatterEffect: ParticleEffect {
    private struct Petal {
        let particle: SpriteParticle
        let phaseDegrees: Int
        var velocity: SIMD3<Float>
    }

    private var petals: [Petal] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 300
        petals.removeAll()

        let spritePath = K2L("이팩트\\sakura01.spr")
        let actionPath = K2L("이팩트\\sakura01.act")

        for _ in 0..<50 {
            let particle = SpriteParticle(position: position)
            particle.setSprite(spritePath)
            particle.setAction(actionPath)
            particle.scale = Float(Int.random(in: 0..<6) + 22) / 70.0
            particle.frameDelay = Float(Int.random(in: 0..<3) + 2) * 0.15
            particle.angle = Float(Int.random(in: 0..<360))
            particle.alpha = 250
            particle.flags = 0

            let phase = Int.random(in: 0..<360)
            petals.append(Petal(particle: particle, phaseDegrees: phase, velocity: .zero))
        }
    }

    public override func close() {
        petals.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        for index in petals.indices {
            let particle = petals[index].particle
            particle.elapsedFrames += 1
            particle.alpha = UInt8(max(Int(particle.alpha) - 3, 0))

            let phase = petals[index].phaseDegrees
            let step = SIMD3<Float>(
                EffectSpace.cosine(degrees: phase) * 0.2,
                particle.frameDelay,
                EffectSpace.sine(degrees: phase) * 0.2
            )
            petals[index].velocity += step
            let vel = petals[index].velocity
            particle.position = SIMD3<Float>(
                position.x + vel.x,
                position.y + vel.y - 40.0,
                position.z + vel.z
            )
            particle.advanceFrame(assets: context.assets)
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for petal in petals where petal.particle.alpha > 0 {
            petal.particle.render(into: &collector, assets: assets)
        }
    }
}
