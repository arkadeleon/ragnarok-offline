//
//  MeteorEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Falling sprite meteor shower and carrot-beat meteor effects (`ef_unk_1099`, `ef_unk_1111`, `ef_unk_1106`, `ef_unk_1112`).
@MainActor
public final class MeteorEffect: ParticleEffect {
    private var particles: [SpriteParticle] = []
    private var quakeFrame: Int = -1

    public override func open(context: EffectTickContext) {
        particles.removeAll()
        quakeFrame = -1

        switch effectID {
        case .ef_unk_1106, .ef_unk_1112:
            let particle = SpriteParticle(position: position)
            particle.setSprite(K2L("이팩트\\su_cn_meteor\\su_cn_meteor.spr"))
            particle.setAction(K2L("이팩트\\su_cn_meteor\\su_cn_meteor.act"))
            particle.frameDelay = 4.0
            particle.loopMode = .oneTime
            if effectID == .ef_unk_1106 {
                particle.alpha = 100
            }
            particles.append(particle)
            quakeFrame = 16

        case .ef_unk_1099, .ef_unk_1111:
            let counts = [3, 3, 5, 5, 7]
            let clampedLevel = max(1, min(effectLevel, counts.count))
            let count = counts[clampedLevel - 1]
            let span = Float(count * 5)

            for _ in 0..<count {
                let offsetX = Float.random(in: (-span * 0.5)...(span * 0.5))
                let offsetZ = Float.random(in: (-span * 0.5)...(span * 0.5))
                let particlePosition = SIMD3<Float>(
                    position.x + offsetX,
                    position.y,
                    position.z + offsetZ
                )
                let particle = SpriteParticle(position: particlePosition)
                particle.setSprite(K2L("이팩트\\su_lunaticcarrotbeat\\su_lunaticcarrotbeat.spr"))
                particle.setAction(K2L("이팩트\\su_lunaticcarrotbeat\\su_lunaticcarrotbeat.act"))
                particle.frameDelay = 4.0
                particle.loopMode = .oneTime
                if effectID == .ef_unk_1099 {
                    particle.alpha = 100
                }
                particles.append(particle)
            }
            quakeFrame = 16

        default:
            break
        }
    }

    public override func close() {
        particles.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !particles.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        if quakeFrame >= 0 && frame == quakeFrame {
            context.world.shakeCamera(amplitude: 0.4, duration: 0.3, frequency: 30)
        }

        for particle in particles {
            particle.elapsedFrames += 1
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
        for particle in particles {
            particle.render(into: &collector, assets: assets)
        }
    }
}
