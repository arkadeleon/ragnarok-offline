//
//  ChargingPierceNewEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Fourth-job Dragon Knight charging pierce floating STR counters (`ef_dk_chargingpierce`).
@MainActor
public final class ChargingPierceNewEffect: ParticleEffect {
    private static let slotOffsets: [SIMD3<Float>] = [
        SIMD3<Float>(-7.5, -23.45, 0.0),
        SIMD3<Float>(-3.75, -23.45, 0.0),
        SIMD3<Float>(0.0, -23.45, 0.0),
        SIMD3<Float>(3.75, -23.45, 0.0),
        SIMD3<Float>(7.5, -23.45, 0.0),
        SIMD3<Float>(-7.5, -20.0, 0.0),
        SIMD3<Float>(-3.75, -20.0, 0.0),
        SIMD3<Float>(0.0, -20.0, 0.0),
        SIMD3<Float>(3.75, -20.0, 0.0),
        SIMD3<Float>(7.5, -20.0, 0.0),
    ]

    private var emitters: [STRParticle] = []

    public func setCount(_ count: Int) {
        guard count >= 0, count <= 10 else {
            return
        }
        if emitters.count > count {
            close()
        }
        for index in emitters.count..<count {
            let offset = Self.slotOffsets[index]
            let emitter = STRParticle(position: position)
            emitter.load("DRAGON_KNIGHT\\DK_CHARGINGPIERCE\\chargingpierce_cast2\\chargingpierce_cast2.str")
            emitter.offset = offset
            emitter.holdLastFrame = true
            emitter.scale = 0.75
            emitter.renderMode = .screen
            emitters.append(emitter)
        }
    }

    public override func open(context: EffectTickContext) {
        retained = true
        if effectLevel > 0 {
            setCount(min(effectLevel, 10))
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees
        let pitch = context.world.cameraPitchDegrees

        for emitter in emitters {
            emitter.position = position + ParticleMath.viewOffsetToEffectOffset(
                emitter.offset,
                cameraYawDegrees: yaw,
                cameraPitchDegrees: pitch
            )
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        emitters.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
