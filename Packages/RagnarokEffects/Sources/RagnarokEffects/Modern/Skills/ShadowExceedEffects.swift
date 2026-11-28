//
//  ShadowExceedEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Directional Shadow Exceed STR burst that spawns `ef_kagemusya` upon completion (`ef_shadow_exceed`).
@MainActor
public final class ShadowExceedEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var hasSpawnedFinish: Bool = false

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        hasSpawnedFinish = false

        let targetState = ownerObjectID.flatMap { context.world.targetState(for: $0) }
        let direction = (targetState?.directionIndex ?? 0) % 8
        let facingDegrees = Int(targetState?.facingAngle ?? 0)

        let isBack = (2...5).contains(direction)
        let shadow = STRParticle(position: position)
        let bottom = STRParticle(position: position)
        shadow.renderMode = .screen
        bottom.renderMode = .screen

        if isBack {
            shadow.load("shadow_exceed\\shadow_exceed\\shadow_exceed_b_shadow.str")
            bottom.load("shadow_exceed\\shadow_exceed\\shadow_exceed_b_shadow_bottom.str")
        } else {
            shadow.load("shadow_exceed\\shadow_exceed\\shadow_exceed_f_shadow.str")
            bottom.load("shadow_exceed\\shadow_exceed\\shadow_exceed_f_shadow_bottom.str")
        }

        let offsetX = 0.3 - EffectSpace.sine(degrees: facingDegrees) * 5.0
        let offsetY = EffectSpace.cosine(degrees: facingDegrees) * -3.5 - 7.3
        let viewOffset = SIMD3<Float>(offsetX, offsetY, 0.0)
        shadow.offset = viewOffset
        bottom.offset = viewOffset

        emitters = [shadow, bottom]
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\SHC_SHADOW_EXCEED.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
            let worldOffset = ParticleMath.viewOffsetToEffectOffset(
                emitter.offset,
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            emitter.position = position + worldOffset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }

        if emitters.isEmpty && !hasSpawnedFinish {
            hasSpawnedFinish = true
            let child = EffectSpawnRequest(
                effectID: .ef_kagemusya,
                worldPosition: EffectSpace.toWorldPosition(position),
                ownerObjectID: ownerObjectID,
                targetObjectID: targetObjectID
            )
            context.spawnChildEffect(child)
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

/// Updated Shadow Cross billboard Shadow Exceed STR burst (`ef_shc_shadow_exceed`).
@MainActor
public final class ShadowExceedNewEffect: ParticleEffect {
    private var frontEmitters: [STRParticle] = []
    private var backEmitters: [STRParticle] = []
    private var drawBackEmitters: Bool = false
    private var hasSpawnedFinish: Bool = false

    public override func open(context: EffectTickContext) {
        retained = true
        frontEmitters.removeAll()
        backEmitters.removeAll()
        drawBackEmitters = false
        hasSpawnedFinish = false

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\SHC_SHADOW_EXCEED.wav"))

        let frontBottom = STRParticle(position: position)
        frontBottom.load("SHADOW_CROSS\\SHC_SHADOW_EXCEED\\shadow_exceed\\shadow_exceed_f_shadow_bottom.str")
        frontBottom.offset = SIMD3<Float>(0.0, -12.0, 0.0)
        frontBottom.scale = 0.14
        frontBottom.renderMode = .billboard

        let frontMain = STRParticle(position: position)
        frontMain.load("SHADOW_CROSS\\SHC_SHADOW_EXCEED\\shadow_exceed\\shadow_exceed_f_shadow.str")
        frontMain.offset = SIMD3<Float>(0.0, -10.0, 0.0)
        frontMain.scale = 0.14
        frontMain.renderMode = .billboard

        frontEmitters = [frontBottom, frontMain]

        let backBottom = STRParticle(position: position)
        backBottom.load("SHADOW_CROSS\\SHC_SHADOW_EXCEED\\shadow_exceed\\shadow_exceed_b_shadow_bottom.str")
        backBottom.offset = SIMD3<Float>(0.0, -12.0, 0.0)
        backBottom.scale = 0.14
        backBottom.renderMode = .billboard

        let backMain = STRParticle(position: position)
        backMain.load("SHADOW_CROSS\\SHC_SHADOW_EXCEED\\shadow_exceed\\shadow_exceed_b_shadow.str")
        backMain.offset = SIMD3<Float>(0.0, -10.0, 0.0)
        backMain.scale = 0.14
        backMain.renderMode = .billboard

        backEmitters = [backBottom, backMain]
    }

    public override func close() {
        frontEmitters.removeAll()
        backEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists && !frontEmitters.isEmpty && !backEmitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let targetState = ownerObjectID.flatMap { context.world.targetState(for: $0) }
        let angleRadians = (targetState?.facingAngle ?? 0) / 180.0 * EffectSpace.clientPi
        let direction = (targetState?.directionIndex ?? 0) % 8
        drawBackEmitters = (2...5).contains(direction)

        let base = SIMD3<Float>(
            position.x - sinf(angleRadians) * 5.0,
            position.y,
            position.z + cosf(angleRadians) * 5.0
        )

        for emitter in frontEmitters {
            emitter.position = base + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        frontEmitters.removeAll { $0.life < 0 }

        for emitter in backEmitters {
            emitter.position = base + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        backEmitters.removeAll { $0.life < 0 }

        if (frontEmitters.isEmpty || backEmitters.isEmpty) && !hasSpawnedFinish {
            hasSpawnedFinish = true
            let child = EffectSpawnRequest(
                effectID: .ef_kagemusya,
                worldPosition: EffectSpace.toWorldPosition(position),
                ownerObjectID: ownerObjectID,
                targetObjectID: targetObjectID
            )
            context.spawnChildEffect(child)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        let active = drawBackEmitters ? backEmitters : frontEmitters
        return active.compactMap { emitter in
            emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world)
        }
    }
}
