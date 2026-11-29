//
//  CloudKillEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Rising toxic cloud sprite grid (`ef_cloud_kill`).
@MainActor
public final class CloudKillEffect: ParticleEffect {
    private var particles: [SpriteParticle] = []
    private var hasScheduledFadeOut: Bool = false

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        particles.removeAll()
        hasScheduledFadeOut = false
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        if !actorExists && !hasScheduledFadeOut {
            hasScheduledFadeOut = true
            emissionStopped = true
            effectLifetime = frame + 50
        }

        let spritePath = K2L("이팩트\\particle3.spr")
        let actionPath = K2L("이팩트\\particle3.act")

        if !emissionStopped {
            if frame % 5 == 0 {
                let center = SpriteParticle(position: position)
                center.setSprite(spritePath)
                center.setAction(actionPath)
                center.life = 10.0 / 60.0
                center.alpha = 220
                particles.append(center)
            }

            if frame % 9 == 0 {
                var offsetZ: Float = -10.0
                while offsetZ <= 10.0 {
                    var offsetX: Float = -10.0
                    while offsetX <= 10.0 {
                        let cellPos = SIMD3<Float>(
                            position.x + offsetX + Float.random(in: -1.5...1.5),
                            position.y,
                            position.z + offsetZ + Float.random(in: -1.5...1.5)
                        )
                        let puff = SpriteParticle(position: cellPos)
                        puff.setSprite(spritePath)
                        puff.setAction(actionPath)
                        puff.life = 40.0 / 60.0
                        puff.alpha = 180
                        particles.append(puff)
                        offsetX += 4.0
                    }
                    offsetZ += 4.0
                }
            }
        }

        for particle in particles {
            particle.elapsedFrames += 1
            particle.position.y -= 0.15
            particle.alpha = UInt8(max(Int(particle.alpha) - 4, 0))
            particle.advanceFrame(assets: context.assets)
        }
        particles.removeAll { !$0.isActive }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in particles where particle.alpha > 0 {
            particle.render(into: &collector, assets: assets)
        }
    }
}
