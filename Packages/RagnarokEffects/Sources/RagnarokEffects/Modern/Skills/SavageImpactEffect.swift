//
//  SavageImpactEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Screen-angle oriented STR slash dash (`ef_savage_impact`).
@MainActor
public final class SavageImpactEffect: ParticleEffect {
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        let angle = ParticleMath.screenAngle(
            from: position,
            to: sourcePosition,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )

        let slash = STRParticle(position: position)
        slash.load("savage_impact\\savage_impact\\savage_impact.str")
        slash.angle = angle
        slash.renderMode = .screen
        emitter = slash

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\SHC_SAVAGE_IMPACT.wav"))
    }

    public override func close() {
        emitter = nil
    }

    public override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }
        emitter.position = SIMD3<Float>(position.x, position.y - 12.0, position.z)
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let emitter,
              let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
