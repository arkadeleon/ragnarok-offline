//
//  JupitelThunderHitEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import simd

/// Cycling electric plasma blast billboards (`ef_thunder_plazma_blast`).
final class JupitelThunderHitEffect: ParticleEffect {
    private var textures: [String] = []
    private var sparkParticle: Particle?
    private var hitParticle: Particle?
    private var textureIndex: Int = 0

    override func open(context: EffectTickContext) {
        effectLifetime = 250
        textures.removeAll()
        sparkParticle = nil
        hitParticle = nil
        textureIndex = 0

        if effectID != .ef_thunder_plazma_blast {
            let spark = Particle(position: position)
            let sparkTexture = effectID == .ef_yufitel2 ? "effect\\pokjuk_d.bmp" : "effect\\thunder_pang.bmp"
            spark.setTexture(sparkTexture)
            sparkParticle = spark
        }

        switch effectID {
        case .ef_yufitel2:
            textures = [
                "effect\\twirl_soft.bmp",
                "effect\\thunder_ball_b.bmp",
                "effect\\twirl_soft.bmp",
                "effect\\thunder_ball_c.bmp",
                "effect\\twirl_soft.bmp",
            ]
        default:
            textures = [
                "effect\\thunder_plazma_blast_a.bmp",
                "effect\\thunder_plazma_blast_b.bmp",
                "effect\\thunder_ball_d.bmp",
                "effect\\thunder_ball_e.bmp",
                "effect\\thunder_ball_f.bmp",
            ]
        }

        let hit = Particle(position: position)
        hit.elapsedFrames = -10
        hit.scale = 7.5
        hit.setTexture("effect\\thunder_plazma_blast_a.bmp")
        hitParticle = hit
    }

    override func close() {
        sparkParticle = nil
        hitParticle = nil
    }

    override func evaluateIsAlive() -> Bool {
        if effectID != .ef_thunder_plazma_blast {
            return ownerObjectID == nil || !isFinished
        }
        return actorExists
    }

    override func onProcess(context: EffectTickContext) {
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
                    sparkParticle.transform = rotX * EffectSpace.makeScaleMatrix(scale, scale, 1.0)
                    sparkParticle.position = elevated
                }
            }
        }

        if let hitParticle, !textures.isEmpty {
            hitParticle.elapsedFrames += 1
            if hitParticle.elapsedFrames >= 0 {
                textureIndex = (textureIndex + 1) % textures.count
                hitParticle.setTexture(textures[textureIndex])
                hitParticle.transform = rotX * EffectSpace.makeScaleMatrix(hitParticle.scale, hitParticle.scale, 1.0)
                hitParticle.position = elevated
            }
        }
    }

    override func collectParticles(into collector: inout EffectPrimitiveBatchCollector, context: EffectRenderContext) {
        if let sparkParticle, sparkParticle.elapsedFrames >= 0 {
            sparkParticle.collect(into: &collector, context: context, usesTransformDirectly: false)
        }
        if let hitParticle, hitParticle.elapsedFrames >= 0 {
            hitParticle.collect(into: &collector, context: context, usesTransformDirectly: false)
        }
    }
}
