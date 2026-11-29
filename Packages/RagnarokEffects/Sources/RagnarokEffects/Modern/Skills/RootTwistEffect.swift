//
//  RootTwistEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Snaring root-twist sprite attached to an actor (`ef_su_sv_roottwist`).
@MainActor
public final class RootTwistEffect: ParticleEffect {
    private var particle: SpriteParticle?

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999

        let sprite = SpriteParticle(position: position, renderOptions: 0x301)
        sprite.effectID = effectID
        sprite.columnIndex = 0
        sprite.rowIndex = 0
        sprite.groupIndex = 1
        sprite.setSprite(K2L("이팩트\\su_sv_roottwist\\su_sv_roottwist.spr"))
        sprite.setAction(K2L("이팩트\\su_sv_roottwist\\su_sv_roottwist.act"))
        sprite.frameDelay = 8.0
        sprite.depthOffset = 0.00015
        particle = sprite

        if effectID == .ef_su_sv_roottwist {
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\su_roottwist.wav"))
        }
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }
        particle.elapsedFrames += 1
        particle.position = SIMD3<Float>(position.x, position.y + 3.0, position.z)
        particle.advanceFrame(assets: context.assets)
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        particle?.render(into: &collector, assets: assets)
    }
}
