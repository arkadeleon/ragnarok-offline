//
//  MagnumBreakEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Expanding fiery shockwave ring and central blast.
@MainActor
public final class MagnumBreakEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 30
        particles.removeAll()

        let ring = Particle(position: position)
        ring.setTexture("effect\\ring_yellow.tga")
        ring.scale = 4.0
        ring.alpha = 255
        particles.append(ring)

        let blast = Particle(position: position)
        blast.setTexture(K2L("effect\\대폭발.tga"))
        blast.scale = 5.0
        blast.alpha = 255
        particles.append(blast)
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for (index, particle) in particles.enumerated() {
            particle.position = position
            particle.scale += index == 0 ? 1.2 : 0.8
            particle.alpha = UInt8(max(Int(particle.alpha) - 9, 0))
            particle.transform = rotX * ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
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
        for particle in particles where particle.alpha > 0 {
            particle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
