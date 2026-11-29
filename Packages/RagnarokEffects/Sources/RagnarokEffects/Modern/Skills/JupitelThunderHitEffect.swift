//
//  JupitelThunderHitEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Cycling electric plasma blast billboards (`ef_thunder_plazma_blast`).
@MainActor
public final class JupitelThunderHitEffect: ParticleEffect {
    private var textures: [String] = []
    private var sparkParticle: Particle?
    private var hitParticle: Particle?
    private var textureIndex: Int = 0

    public override func open(context: EffectTickContext) {
        effectLifetime = 250
        textures.removeAll()
        sparkParticle = nil
        hitParticle = nil
        textureIndex = 0

        if effectID != .ef_thunder_plazma_blast {
            let spark = Particle(position: position)
            spark.setTexture("effect\\thunder_pang.bmp")
            sparkParticle = spark
        }

        textures = [
            "effect\\thunder_plazma_blast_a.bmp",
            "effect\\thunder_plazma_blast_b.bmp",
            "effect\\thunder_ball_d.bmp",
            "effect\\thunder_ball_e.bmp",
            "effect\\thunder_ball_f.bmp",
        ]

        let hit = Particle(position: position)
        hit.elapsedFrames = -10
        hit.scale = 7.5
        hit.setTexture(textures[0])
        hitParticle = hit
    }

    public override func close() {
        sparkParticle = nil
        hitParticle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        if effectID != .ef_thunder_plazma_blast {
            return ownerObjectID == nil || !isFinished
        }
        return actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)
        let elevated = SIMD3<Float>(position.x, position.y - 5.0, position.z)

        if let sparkParticle {
            sparkParticle.elapsedFrames += 1
            if sparkParticle.elapsedFrames >= 0 {
                if sparkParticle.elapsedFrames == 10 {
                    sparkParticle.elapsedFrames = -10
                } else {
                    let scale = Float(sparkParticle.elapsedFrames) * 2.5
                    sparkParticle.scale = scale
                    sparkParticle.transform = rotX * ParticleMath.makeScaleMatrix(scale, scale, 1.0)
                    sparkParticle.position = elevated
                }
            }
        }

        if let hitParticle, !textures.isEmpty {
            hitParticle.elapsedFrames += 1
            if hitParticle.elapsedFrames >= 0 {
                textureIndex = (textureIndex + 1) % textures.count
                hitParticle.setTexture(textures[textureIndex])
                hitParticle.transform = rotX * ParticleMath.makeScaleMatrix(hitParticle.scale, hitParticle.scale, 1.0)
                hitParticle.position = elevated
            }
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        if let sparkParticle, sparkParticle.elapsedFrames >= 0 {
            sparkParticle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
        if let hitParticle, hitParticle.elapsedFrames >= 0 {
            hitParticle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}
