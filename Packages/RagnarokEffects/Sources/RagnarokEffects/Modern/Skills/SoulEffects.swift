//
//  SoulEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Orbiting soul-energy pairs scaled and colored by collected count (`ef_soul_collect`).
@MainActor
public final class SoulCollectEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        rotationParameter = 0
        syncPairCount(to: effectLevel)
    }

    public override func close() {
        particles.removeAll()
    }

    public func syncPairCount(to targetCount: Int) {
        guard targetCount >= 0 else {
            return
        }
        let currentPairs = particles.count / 2
        if currentPairs < targetCount {
            for _ in 0..<(targetCount - currentPairs) {
                addParticlePair()
            }
        } else if currentPairs > targetCount {
            let removeCount = min(particles.count, (currentPairs - targetCount) * 2)
            particles.removeLast(removeCount)
        }
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pairs = particles.count / 2
        guard pairs > 0 else {
            return
        }

        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotMatrix = EffectSpace.rotationX(radians: pitchRadians) * EffectSpace.rotationZ(radians: EffectSpace.clientPi)

        for particle in particles {
            let index = particle.columnIndex
            if index >= pairs - 5 {
                let group = index / 5
                var maxAlpha = 255
                switch group {
                case 0:
                    particle.scale = 2.0
                    particle.setColor(0, 255, 0)
                    maxAlpha = 150
                case 1:
                    particle.scale = 3.5
                    particle.setColor(0, 255, 0)
                    maxAlpha = 150
                case 2:
                    particle.scale = 3.5
                    particle.setColor(255, 0, 0)
                    maxAlpha = 255
                case 3:
                    particle.scale = 5.5
                    particle.setColor(255, 0, 0)
                    maxAlpha = 255
                default:
                    break
                }

                if particle.rowIndex == 1 {
                    particle.scale *= 0.5
                    particle.setColor(255, 255, 255)
                    maxAlpha = 255
                }

                let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
                particle.transform = rotMatrix * scaleMatrix
                particle.alpha = UInt8(min(maxAlpha, Int(particle.alpha) + 2))

                let visibleCount = min(5, pairs)
                let step = 360 / max(1, visibleCount)
                let angleDegrees = Float(step * (index - group * 5)) + rotationParameter
                let angleRadians = angleDegrees / 180.0 * EffectSpace.clientPi
                let radius: Float = 10.0
                particle.position = SIMD3<Float>(
                    position.x + sinf(angleRadians) * radius,
                    position.y - radius,
                    position.z + cosf(angleRadians) * radius
                )
            } else {
                particle.alpha = 0
            }
        }

        var nextRotation = rotationParameter + 0.5
        if nextRotation > 360.0 {
            nextRotation -= 360.0
        }
        rotationParameter = nextRotation
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in particles where particle.alpha > 0 {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }

    private func addParticlePair() {
        let column = particles.count / 2
        for layer in 0..<2 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\soul_collect\\soul_collect.bmp")
            particle.effectID = effectID
            particle.columnIndex = column
            particle.rowIndex = layer
            particle.groupIndex = 1
            particle.alpha = 0
            particles.append(particle)
        }
    }
}

/// Floating overhead Soul Unity emblem billboard (`ef_soul_unity`).
@MainActor
public final class SoulUnityEffect: ParticleEffect {
    public var isRiding: Bool = false
    private var particle: Particle?

    public override func open(context: EffectTickContext) {
        let quad = Particle(position: position)
        quad.setTexture("effect\\soul_unity\\soul_unity.bmp")
        quad.effectID = effectID
        quad.columnIndex = 1
        quad.rowIndex = 0
        quad.groupIndex = 1
        quad.scale = 2.5
        particle = quad
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }

        let offset = SIMD3<Float>(0, isRiding ? -20.0 : -15.0, 0)
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let yawRadians = context.world.cameraYawDegrees / 180.0 * EffectSpace.clientPi
        let billboard = EffectSpace.rotationY(radians: yawRadians) * EffectSpace.rotationX(radians: pitchRadians)
        let rotatedOffset = EffectSpace.transformVector(offset, by: billboard)
        let worldPos = position + rotatedOffset

        let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        let translation = ParticleMath.makeTranslationMatrix(worldPos)
        particle.position = worldPos
        particle.transform = translation * billboard * scaleMatrix
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        particle?.render(
            into: &collector,
            world: world,
            assets: assets,
            usesTransformDirectly: true,
            uvTop: 1.0,
            uvBottom: 0.0
        )
    }
}
