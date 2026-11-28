//
//  RichManKimEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Floating coin-pouch icons rising around the Rich Man Kim skill area.
@MainActor
public final class RichManKimEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        particles.removeAll()
        for index in 0..<6 {
            let spot = ParticleMath.randomDiscPoint(center: position, radius: 8.0)
            let particle = Particle(position: spot)
            particle.setTexture("effect\\pocket.bmp")
            particle.scale = 2.0
            particle.alpha = 220
            particle.elapsedFrames = index * 5
            particles.append(particle)
        }
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)
        for particle in particles {
            particle.position.y -= 0.2
            if particle.position.y < position.y - 25.0 {
                let spot = ParticleMath.randomDiscPoint(center: position, radius: 8.0)
                particle.position = spot
            }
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
        for particle in particles {
            particle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
