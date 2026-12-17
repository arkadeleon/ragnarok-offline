//
//  StealEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Radial burst of shrinking, terrain-bouncing sparkle sprites.
final class StealEffect: ParticleEffect {
    private struct Spark {
        let particle: SpriteParticle
        let yaw: Int
        let shrink: Float
        let liftStep: Float
        let scaleStep: Float
        let initialOffset: SIMD3<Float>
        var lift: Float
        var offset: SIMD3<Float>
    }

    private var sparks: [Spark] = []

    override func open(context: EffectTickContext) {
        effectLifetime = 50
        sparks.removeAll()

        let sprPath = "이팩트\\particle7.spr"
        let actPath = "이팩트\\particle7.act"
        let life = Float(effectLifetime)

        for index in 0..<10 {
            let yaw = Int.random(in: 0..<360)
            let pitch = Int.random(in: 0..<100) - 50

            let frameDelay = Float(Int.random(in: 0..<50) + 50) / 100.0
            let shrink = -(frameDelay / life) * 0.5

            let lift = -Float(Int.random(in: 0..<90) + 60) / 100.0
            let liftStep = -(lift / life) * 2.0

            let scale = Float(Int.random(in: 0..<100) + 100) / 100.0
            let scaleStep = -(scale / life)

            let rotation = EffectSpace.rotationX(radians: EffectSpace.radian(degrees: pitch))
                * EffectSpace.rotationY(radians: EffectSpace.radian(degrees: yaw))
            let distance = Float(Int.random(in: 0..<4) + 4)
            let initialOffset = EffectSpace.transformVector([0.0, 0.0, distance], by: rotation)
                + [0.0, -10.0, 0.0]

            let particle = SpriteParticle(position: position, renderOptions: 1)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.scale = scale
            particle.frameDelay = frameDelay
            particle.alpha = 255
            particle.setSprite(sprPath)
            particle.setAction(actPath)

            sparks.append(
                Spark(
                    particle: particle,
                    yaw: yaw,
                    shrink: shrink,
                    liftStep: liftStep,
                    scaleStep: scaleStep,
                    initialOffset: initialOffset,
                    lift: lift,
                    offset: .zero
                )
            )
        }
    }

    override func close() {
        sparks.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        for index in sparks.indices {
            let particle = sparks[index].particle
            var lift = sparks[index].lift + sparks[index].liftStep
            let distance = max(sparks[index].shrink + particle.frameDelay, 0.0)

            let rotation = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: sparks[index].yaw))
            let move = EffectSpace.transformVector([0.0, 0.0, distance], by: rotation)

            sparks[index].offset.x += move.x
            sparks[index].offset.y += lift
            sparks[index].offset.z += move.z

            let updatedPosition = position + sparks[index].initialOffset + sparks[index].offset
            let newScale = particle.scale + sparks[index].scaleStep

            if lift > 0.0 {
                let terrainHeight = context.world.terrainHeight(
                    atEffectX: updatedPosition.x,
                    effectZ: updatedPosition.z
                )
                if updatedPosition.y > terrainHeight {
                    lift /= -1.5
                }
            }

            particle.scale = newScale
            particle.frameDelay = distance
            sparks[index].lift = lift
            particle.position = updatedPosition
            particle.elapsedFrames += 1
            particle.advanceFrame(assets: context.assets)
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        for spark in sparks where spark.particle.alpha > 0 && spark.particle.scale > 0 {
            spark.particle.collect(into: &collector, context: context)
        }
    }
}
