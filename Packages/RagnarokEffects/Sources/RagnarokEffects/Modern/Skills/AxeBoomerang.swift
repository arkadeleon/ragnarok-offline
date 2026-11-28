//
//  AxeBoomerang.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Two-phase curved boomerang projectile (`ef_new_axeboomerang` and `ef_shield_shooting`).
@MainActor
public final class AxeBoomerang: ParticleEffect {
    private var emitter: STRParticle?
    private var particlePosition: SIMD3<Float> = .zero
    private var launchPosition: SIMD3<Float> = .zero
    private var trajectoryTime: Float = 1.0
    private var isReturning: Bool = false
    private var isActiveState: Bool = true

    public override func open(context: EffectTickContext) {
        let strPath: String
        switch effectID {
        case .ef_shield_shooting:
            strPath = "shield_shooting\\shield_shooting\\shield_shooting.str"
        default:
            strPath = context.usesMinimalEffects
                ? "mineffect\\new_axeboomerang\\new_axeboomerang\\new_axeboomerang.str"
                : "new_axeboomerang\\new_axeboomerang\\new_axeboomerang.str"
        }

        let particle = STRParticle(position: position)
        particle.load(strPath)
        particle.isLooping = true
        particle.renderMode = .screen

        emitter = particle
        launchPosition = sourcePosition
        particlePosition = position
        trajectoryTime = 1.0
        isReturning = false
        isActiveState = true
    }

    public override func close() {
        emitter = nil
    }

    public override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }
        guard actorExists else {
            isActiveState = false
            return
        }

        if let sourceObjectID, let sourceState = context.world.targetState(for: sourceObjectID) {
            launchPosition = sourceState.effectPosition
        }

        let curveScale: Float
        let curveAngle: Float
        if !isReturning {
            trajectoryTime -= 0.05
            if trajectoryTime <= 0.0 {
                isReturning = true
            }
            curveScale = 20.0
            curveAngle = 1.745329
        } else {
            trajectoryTime += 0.02
            curveScale = 40.0
            curveAngle = 4.537855
        }

        let delta = launchPosition - position
        let length = simd_length(delta)
        let offset = length > 0 ? (delta / length) * curveScale : .zero
        let rotated = EffectSpace.transformVector(offset, by: EffectSpace.rotationY(radians: curveAngle))
        let control = launchPosition + rotated

        let u = 1.0 - trajectoryTime
        particlePosition = launchPosition * (u * u)
            + control * (2.0 * trajectoryTime * u)
            + position * (trajectoryTime * trajectoryTime)

        if trajectoryTime >= 1.0 {
            isActiveState = false
        }

        emitter.position = particlePosition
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
