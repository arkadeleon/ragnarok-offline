//
//  BashEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Radial flash and slash impact burst.
@MainActor
public final class BashEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 40
        particles.removeAll()

        for index in 0..<6 {
            let particle = Particle(position: position)
            particle.setTexture(index % 2 == 0 ? "effect\\alpha_center.tga" : "effect\\alpha_down.tga")
            particle.scale = 3.0 + Float(index) * 0.8
            particle.angleZ = Float(index * 60)
            particle.alpha = 220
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
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        for particle in particles {
            particle.position = SIMD3<Float>(position.x, position.y - 8.0, position.z)
            particle.scale += 0.25
            particle.alpha = UInt8(max(Int(particle.alpha) - 6, 0))
            let rot = EffectSpace.rotationX(radians: pitchRadians)
                * EffectSpace.rotationZ(radians: particle.angleZ / 180.0 * EffectSpace.clientPi)
            particle.transform = rot * ParticleMath.makeScaleMatrix(particle.scale, particle.scale, 1.0)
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
