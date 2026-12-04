//
//  CrimsonArrowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokConstants
import RagnarokCore
import RagnarokRendering
import simd

/// Screen-angle oriented STR projectile shots (`ef_crimsonarrow`, `ef_rhythmshooting_shot`, `ef_frenzy_shot`, `ef_unlucky_rush`, `ef_judgement_cross_shot`).
final class CrimsonArrowEffect: ParticleEffect {
    private var emitter: STRParticle?

    override func open(context: EffectTickContext) {
        let (origin, destination) = directionalEndpoints()
        let angle = ParticleMath.screenAngle(
            from: origin,
            to: destination,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )

        let arrow = STRParticle(position: position)
        arrow.renderMode = .screen

        switch effectID {
        case .ef_crimsonarrow:
            arrow.load("crimsonarrow\\crimsonarrow\\crimsonarrow.str")
            arrow.offset = [0, -13.0, 0]
            arrow.transform.angle = angle
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_CRIMSON_ARROW1.wav"))
        case .ef_rhythmshooting_shot:
            arrow.load("rhythmshooting\\rhythmshooting_shot\\rhythmshooting_shot.str")
            arrow.offset = [0, -8.0, 0]
            arrow.transform.angle = angle + 180.0
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\TR_RHYTHMSHOOTING.wav"))
        case .ef_unlucky_rush:
            arrow.load("unlucky_rush\\unlucky_rush\\unlucky_rush.str")
            arrow.transform.angle = angle
        case .ef_judgement_cross_shot:
            arrow.load("judgement_cross\\judgement_cross_shot\\judgement_cross_shot.str")
            arrow.transform.angle = angle + 180.0
        case .ef_frenzy_shot:
            arrow.load("frenzy_shot\\frenzy_shot\\frenzy_shot.str")
            arrow.offset = [0, -4.0, 0]
            arrow.transform.angle = angle
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\ABC_FRENZY_SHOT.wav"))
        default:
            arrow.load("crimsonarrow\\crimsonarrow\\crimsonarrow.str")
            arrow.transform.angle = angle
        }

        emitter = arrow
    }

    override func close() {
        emitter = nil
    }

    override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.life >= 0
    }

    override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }
        emitter.position = position + emitter.offset
        emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
    }

    override func collectSTRPayloads(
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
