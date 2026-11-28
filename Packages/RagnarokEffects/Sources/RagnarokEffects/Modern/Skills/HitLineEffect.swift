//
//  HitLineEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Radiating white hit-line streaks.
@MainActor
public final class HitLineEffect: ParticleEffect {
    private var particles: [Particle] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 200
        particles.removeAll()

        for index in 0..<8 {
            let particle = Particle(position: position)
            particle.setTexture("effect\\white02.bmp")
            particle.angleZ = Float(index * 45)
            particle.scale = 2.0
            particle.alpha = 240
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
        for particle in particles {
            particle.position = SIMD3<Float>(position.x, position.y - 8.0, position.z)
            particle.scale += 0.35
            particle.alpha = UInt8(max(Int(particle.alpha) - 8, 0))
            let rotZ = EffectSpace.rotationZ(radians: particle.angleZ / 180.0 * EffectSpace.clientPi)
            particle.transform = rotZ * ParticleMath.makeScaleMatrix(particle.scale, 1.0, 1.0)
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
