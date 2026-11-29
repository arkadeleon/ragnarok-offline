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
@MainActor
public final class RotateItemEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        particles.removeAll()
        let texturePath = K2L("유저인터페이스\\item\\쿠나이_독.bmp")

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

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        guard frame >= 5, !particles.isEmpty else {
            return
        }

        let lead = particles[0]
        lead.angleY = Float((Int(lead.angleY) + 18) % 360)

        for index in 1..<particles.count {
            let current = particles[index]
            let prev = particles[index - 1]
            current.angleY = Float((Int(prev.angleY) - 5 + 360) % 360)
            let drop = (index == 1) ? 150 : 25
            current.alpha = UInt8(max(Int(prev.alpha) - drop, 0))
        }

        let pitchRadians = -(context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi)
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
            let scaleMatrix = ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
            let rotY = EffectSpace.rotationY(radians: EffectSpace.radian(degrees: angleDeg + 45))
            let translation = ParticleMath.makeTranslationMatrix(offset)
            particle.transform = translation * rotY * rotX * scaleMatrix
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard frame >= 5 else {
            return
        }
        for particle in particles where particle.alpha > 0 {
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false
            )
        }
    }
}
