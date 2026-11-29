//
//  TunaPartyEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Orbiting 8-direction tuna sprite shield (`ef_tunaparty`).
@MainActor
public final class TunaPartyEffect: ParticleEffect {
    private var particle: SpriteParticle?
    private var phase: Float = 0.0

    public override func open(context: EffectTickContext) {
        effectLifetime = 9999
        phase = 0.0

        let sprite = SpriteParticle(position: position, renderOptions: 0x101)
        sprite.effectID = effectID
        sprite.columnIndex = 1
        sprite.rowIndex = 0
        sprite.groupIndex = 1
        sprite.setSprite(K2L("이팩트\\su_tunaparty\\su_tunaparty.spr"))
        sprite.setAction(K2L("이팩트\\su_tunaparty\\su_tunaparty.act"))
        sprite.loopMode = .manual
        particle = sprite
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
        phase += 0.05
        particle.position = SIMD3<Float>(
            position.x + sinf(phase) * 10.0,
            position.y - 10.0,
            position.z + cosf(phase) * 10.0
        )

        var angle = phase / EffectSpace.clientPi * 180.0
        if angle > 360.0 {
            angle -= Float(Int(angle / 360.0) * 360)
        }
        angle -= context.world.cameraYawDegrees
        if angle < 0.0 {
            angle += 360.0
        }
        var direction = Int((Double(angle) - 157.5) / 45.0)
        if direction < 0 {
            direction += 8
        }
        particle.frame = direction
        particle.elapsedFrames += 1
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
