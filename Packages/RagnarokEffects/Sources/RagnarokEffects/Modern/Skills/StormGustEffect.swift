//
//  StormGustEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Drifting tilted ice crystal shards for storm-gust ground frost.
@MainActor
public final class StormGustEffect: ParticleEffect {
    private struct Shard {
        let particle: Particle
        let yawDegrees: Int
        var speed: Float
        var offset: SIMD3<Float>
    }

    private var shards: [Shard] = []

    public override func open(context: EffectTickContext) {
        shards.removeAll()
        guard !context.usesMinimalEffects else {
            return
        }

        for _ in 0..<2 {
            let yaw = Int.random(in: 0..<360)
            let speed: Float = 1.5
            let particle = Particle(position: position)
            particle.setTexture("effect\\ice.tga")
            particle.alpha = 250
            particle.scale = Float(Int.random(in: 0..<100) + 400) / 100.0
            let initialOffset = SIMD3<Float>(
                EffectSpace.sine(degrees: yaw) * speed,
                20.0,
                -EffectSpace.cosine(degrees: yaw) * speed
            )
            shards.append(Shard(particle: particle, yawDegrees: yaw, speed: speed, offset: initialOffset))
        }
    }

    public override func close() {
        shards.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in shards.indices {
            let particle = shards[index].particle
            particle.elapsedFrames += 1
            if particle.elapsedFrames == 3 {
                shards[index].speed = 0.0
            }

            let rot = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: shards[index].yawDegrees))
                * EffectSpace.rotationX(radians: EffectSpace.radian(degrees: 100))
            let forward = SIMD3<Float>(rot.columns.2.x, rot.columns.2.y, rot.columns.2.z)
            shards[index].offset += forward * shards[index].speed

            particle.position = position
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let translation = ParticleMath.makeTranslationMatrix(shards[index].offset)
            particle.transform = translation * rot * scaleMatrix
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for shard in shards {
            shard.particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }
}
