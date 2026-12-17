//
//  CloudEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Drifting ambient map cloud billboard with breathing scale and fade cycle (`ef_map_cloud`).
final class CloudEffect: ParticleEffect {
    var red: UInt8 = 255
    var green: UInt8 = 255
    var blue: UInt8 = 255
    var scaleBase: Float = 0
    var scaleRange: Float = 0
    var scaleAmplitude: Float = 0
    var fadeInStep: Float = 0
    var fadeOutStep: Float = 0
    var fadeInBase: Int = 0
    var fadeInRange: Int = 0
    var fadeOutBase: Int = 0
    var fadeOutRange: Int = 0
    var offsetRangeX: Float = 0
    var offsetRangeY: Float = 0
    var offsetRangeZ: Float = 0
    var renderFlag: UInt8 = 1

    private var particle: Particle?
    private var driftX: Int = 0
    private var driftTargetX: Int = 0
    private var driftZ: Int = 0
    private var driftTargetZ: Int = 0
    private var phase: Int = 0
    private var baseScale: Float = 0
    private var alpha: Float = 0
    private var fadeInEnd: Int = 0
    private var fadeOutStart: Int = 0

    override func open(context: EffectTickContext) {
        let particle = Particle(position: position)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
        particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
        self.particle = particle
    }

    override func close() {
        particle = nil
    }

    override func resetParticles() {
        driftX = random(360)
        driftTargetX = random(360)
        driftZ = random(360)
        driftTargetZ = random(360)
        phase = random(360)

        let scaleOffset = random(Int(scaleRange))
        alpha = 0.0
        baseScale = Float(scaleOffset) + scaleBase
        fadeInEnd = fadeInBase + random(fadeInRange)
        fadeOutStart = fadeOutBase + random(fadeOutRange)

        guard let particle else {
            return
        }

        particle.elapsedFrames = 0
        particle.offset = [
            Float(random(Int(offsetRangeX))),
            Float(random(Int(offsetRangeY))),
            Float(random(Int(offsetRangeZ))),
        ]
        particle.setColor(red, green, blue)
        particle.alpha = 0
        particle.scale = baseScale
        let textureIndex = random(4) + 1
        particle.setTexture("effect\\cloud\(textureIndex).tga")
    }

    override func evaluateIsAlive() -> Bool {
        actorExists
    }

    override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }

        updateAlpha(particle)
        drift(particle)
        updateScale(particle)
        updateTransform(particle, cameraPitchDegrees: context.world.cameraPitchDegrees)
        particle.elapsedFrames += 1
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        guard let particle else {
            return
        }
        particle.collect(into: &collector, context: context, usesTransformDirectly: false, depthTest: true)
    }

    private func updateAlpha(_ particle: Particle) {
        let elapsed = particle.elapsedFrames
        if elapsed < fadeInEnd {
            alpha = min(fadeInStep + alpha, 255.0)
        } else if elapsed > fadeOutStart {
            alpha -= fadeOutStep
            if alpha <= 0.0 {
                resetParticles()
                return
            }
        }
        particle.alpha = UInt8(clamping: Int(alpha))
    }

    private func drift(_ particle: Particle) {
        stepDrift(&driftX, target: &driftTargetX)
        stepDrift(&driftZ, target: &driftTargetZ)

        particle.offset.x += EffectSpace.sine(degrees: driftX) * 0.05
        particle.offset.z += EffectSpace.sine(degrees: driftZ) * 0.05
        particle.position = particle.offset + position
    }

    private func updateScale(_ particle: Particle) {
        phase = (phase + 1) % 360
        particle.scale = baseScale * scaleAmplitude * EffectSpace.sine(degrees: phase) + baseScale
    }

    private func updateTransform(_ particle: Particle, cameraPitchDegrees: Float) {
        let pitchRadians = cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotation = EffectSpace.rotationX(radians: pitchRadians)
        let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
        particle.transform = rotation * scaleMatrix
    }

    private func stepDrift(_ angle: inout Int, target: inout Int) {
        let goal = target
        if goal > angle {
            angle = min(360, angle + 1)
            target = goal < angle ? random(angle) : goal
        } else {
            angle = max(0, angle - 1)
            target = goal >= angle ? 360 - random(angle) : goal
        }
    }

    private func random(_ range: Int) -> Int {
        guard range > 0 else {
            return 0
        }
        return Int.random(in: 0..<range)
    }
}
