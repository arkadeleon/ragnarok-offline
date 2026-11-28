//
//  PokJukEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Firework burst emitting radial colored spark quads.
@MainActor
public final class PokJukEffect: ParticleEffect {
    private struct Spark {
        let particle: Particle
        var velocity: SIMD3<Float>
    }

    private var sparks: [Spark] = []

    public override func open(context: EffectTickContext) {
        sparks.removeAll()
        let textures = ["effect\\pok1.tga", "effect\\pok2.tga", "effect\\pok3.tga"]

        for index in 0..<24 {
            let particle = Particle(position: SIMD3<Float>(position.x, position.y - 18.0, position.z))
            particle.setTexture(textures[index % textures.count])
            particle.scale = 2.0
            particle.alpha = 255
            particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
            particle.destinationBlend = EffectBlendFactor.one.rawValue

            let yaw = Float(index) * (2.0 * EffectSpace.clientPi / 24.0)
            let speed = Float.random(in: 0.4...1.0)
            let velocity = SIMD3<Float>(cosf(yaw) * speed, -Float.random(in: 0.3...0.9), sinf(yaw) * speed)
            sparks.append(Spark(particle: particle, velocity: velocity))
        }
    }

    public override func close() {
        sparks.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists && sparks.contains { $0.particle.alpha > 0 }
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)

        for index in sparks.indices {
            sparks[index].velocity.y += 0.03
            let particle = sparks[index].particle
            particle.position += sparks[index].velocity
            particle.alpha = UInt8(max(Int(particle.alpha) - 4, 0))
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
        for spark in sparks where spark.particle.alpha > 0 {
            spark.particle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
