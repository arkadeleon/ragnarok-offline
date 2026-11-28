//
//  RedLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Expanding red ring ribbon burst.
@MainActor
public final class RedLineEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 75
        particles.removeAll()

        for index in 0..<4 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\ring_red.tga")
            particle.scale = 3.0 + Float(index) * 2.0
            particle.alpha = 200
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
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for particle in particles {
            particle.position = position
            particle.scale += 0.3
            particle.alpha = UInt8(max(Int(particle.alpha) - 3, 0))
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
