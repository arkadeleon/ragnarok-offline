//
//  CresciveBolt.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Directional STR bolt aimed along the screen-plane vector from target to source (`ef_crescivebolt`).
@MainActor
public final class CresciveBolt: ParticleEffect {
    private var particle: STRParticle?

    public override func open(context: EffectTickContext) {
        let viewDelta = ParticleMath.effectDeltaToViewSpace(
            sourcePosition - position,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        let length = hypotf(viewDelta.x, viewDelta.y)
        var angle: Float = 0.0
        if length > 0 {
            let clamped = min(max(-viewDelta.x / length, -1.0), 1.0)
            angle = acosf(clamped) / EffectSpace.clientPi * 180.0
            if viewDelta.y > 0 {
                angle = 360.0 - angle
            }
        }

        let bolt = STRParticle(position: position)
        bolt.load("crescivebolt\\crescivebolt\\crescivebolt.str")
        bolt.angle = angle
        bolt.renderMode = .screen
        particle = bolt

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\WH_CRESCIVE_BOLT.wav"))
    }

    public override func close() {
        particle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        guard let particle else {
            return false
        }
        return particle.life >= 0
    }

    public override func onProcess(context: EffectTickContext) {
        guard let particle else {
            return
        }
        particle.position = SIMD3<Float>(position.x, position.y - 3.0, position.z)
        particle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        guard let particle,
              let payload = particle.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) else {
            return []
        }
        return [payload]
    }
}
