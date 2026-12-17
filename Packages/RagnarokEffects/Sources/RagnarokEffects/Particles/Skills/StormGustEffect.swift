//
//  StormGustEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Drifting ice crystal shards for storm-gust ground frost.
final class StormGustEffect: ParticleEffect {
    private struct Shard {
        let particle: Particle
        let rotation: simd_float4x4
        var speed: Float
    }

    private var shards: [Shard] = []

    override func open(context: EffectTickContext) {
        shards.removeAll()
        guard !context.usesMinimalEffects else {
            return
        }

        for index in 0..<2 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setTexture("effect\\ice.tga")
            particle.alpha = 250

            let offsetRadius = Float(Int.random(in: 0..<25) + 3)
            let offsetAngle = Int.random(in: 0..<360)
            let offsetX = EffectSpace.sine(degrees: offsetAngle) * offsetRadius
            let offsetZ = -EffectSpace.cosine(degrees: offsetAngle) * offsetRadius
            particle.offset = [offsetX, 20.0, offsetZ]
            particle.scale = Float(Int.random(in: 0..<100) + 400) / 100.0

            let pitchRadians: Float = 100.0 / 180.0 * EffectSpace.clientPi
            let yawRadians = Float(Int.random(in: 0..<360)) / 180.0 * EffectSpace.clientPi
            let rotation = EffectSpace.rotationY(radians: yawRadians) * EffectSpace.rotationX(radians: pitchRadians)

            shards.append(Shard(particle: particle, rotation: rotation, speed: 1.5))
        }
    }

    override func close() {
        shards.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        for index in shards.indices {
            let particle = shards[index].particle
            particle.position = position

            if particle.elapsedFrames == 3 {
                shards[index].speed = 0.0
            }

            let drift = EffectSpace.transformVector([0.0, 0.0, shards[index].speed], by: shards[index].rotation)
            particle.offset += drift

            let translation = EffectSpace.makeTranslationMatrix(particle.offset)
            let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            particle.transform = translation * scaleMatrix

            updateAlpha(for: particle)
            particle.elapsedFrames += 1
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for shard in shards {
            shard.particle.collect(
                into: &collector,
                context: context,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: 0.0,
                uvRight: 1.0,
                depthTest: true
            )
        }
    }

    private func updateAlpha(for particle: Particle) {
        let currentFrame = frame
        var alpha = Int(particle.alpha)
        let remaining = 215 - currentFrame
        var fade = 0
        if currentFrame == remaining - 10, remaining != currentFrame {
            fade = -(alpha / (remaining - currentFrame))
        }
        alpha = min(max(alpha + fade, 0), 254)
        particle.alpha = UInt8(alpha)
    }
}
