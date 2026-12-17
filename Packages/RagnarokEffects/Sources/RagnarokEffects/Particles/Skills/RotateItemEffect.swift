//
//  RotateItemEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Orbiting kunai item trail (`ef_rotate_huumaranka`).
final class RotateItemEffect: ParticleEffect {
    private var particles: [Particle] = []
    private var actorYaw: Float?

    override func open(context: EffectTickContext) {
        particles.removeAll()
        actorYaw = ownerObjectID.flatMap { context.world.targetState(for: $0)?.facingAngle }
        let texturePath = "유저인터페이스\\item\\쿠나이_독.bmp"

        for col in 0..<4 {
            let particle = Particle(position: position)
            particle.columnIndex = col
            particle.setTexture(texturePath)
            particle.scale = 2.5
            particle.setColor(255, 200, 255)
            particle.angleY = 360.0
            particle.starState.speed = 0.4
            particle.starState.radius = 13.0
            particle.alpha = 255
            particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            particles.append(particle)
        }
    }

    override func close() {
        particles.removeAll()
    }

    override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    override func onProcess(context: EffectTickContext) {
        guard frame >= 5, !particles.isEmpty else {
            return
        }

        let lead = particles[0]
        let stepDegrees = lead.starState.speed * 45.0
        lead.angleY = Float(Int(stepDegrees + lead.angleY) % 360)
        if effectID != .ef_rotate_huumaranka,
           let ownerObjectID,
           let state = context.world.targetState(for: ownerObjectID) {
            let nextYaw = Float(Int(stepDegrees + (actorYaw ?? state.facingAngle)) % 360)
            actorYaw = nextYaw
            context.world.applyTargetModifier(.facingYaw(degrees: nextYaw, durationTicks: 2), to: ownerObjectID)
        }

        for index in 1..<particles.count {
            let current = particles[index]
            let prev = particles[index - 1]
            current.angleY = Float((Int(prev.angleY) - 5 + 360) % 360)
            let drop = (index == 1) ? 150 : 25
            current.alpha = UInt8(max(Int(prev.alpha) - drop, 0))
        }

        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for particle in particles {
            particle.position = position
            let angleDeg = Int(particle.angleY)
            let radius = particle.starState.radius
            let offset = SIMD3<Float>(
                radius * EffectSpace.cosine(degrees: angleDeg),
                -8.0,
                radius * EffectSpace.sine(degrees: angleDeg)
            )
            let scaleMatrix = EffectSpace.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let rotY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: angleDeg + 45))
            let translation = EffectSpace.makeTranslationMatrix(offset)
            particle.transform = translation * rotY * rotX * scaleMatrix
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        guard frame >= 5 else {
            return
        }
        for particle in particles where particle.alpha > 0 {
            particle.collect(into: &collector, context: context, usesTransformDirectly: false)
        }
    }
}
