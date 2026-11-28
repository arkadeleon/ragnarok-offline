//
//  GlassWallEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Rising blue protective barrier rings.
@MainActor
public final class GlassWallEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        particles.removeAll()

        for index in 0..<5 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\ring_blue.tga")
            particle.scale = 8.0
            particle.height = Float(index) * 5.0
            particle.alpha = 180
            particles.append(particle)
        }
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished && actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let rotX = EffectSpace.rotationX(radians: EffectSpace.clientPi * 0.5)
        for particle in particles {
            particle.height = (particle.height + 0.3).truncatingRemainder(dividingBy: 25.0)
            particle.position = SIMD3<Float>(position.x, position.y - particle.height, position.z)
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
