//
//  ServantWeaponEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Five-slot floating Dragon Knight Servant Weapon STR array (`ef_servantweapon`).
@MainActor
public final class ServantWeaponEffect: ParticleEffect {
    private let offsets: [SIMD3<Float>] = [
        SIMD3<Float>(-7.0, -2.0, 0.0),
        SIMD3<Float>(-10.0, -12.0, 0.0),
        SIMD3<Float>(0.0, -19.0, 0.0),
        SIMD3<Float>(10.0, -12.0, 0.0),
        SIMD3<Float>(7.0, -2.0, 0.0),
    ]

    private var idleEmitters: [STRParticle?] = Array(repeating: nil, count: 5)
    private var castEmitters: [STRParticle?] = Array(repeating: nil, count: 5)
    private var shotEmitters: [STRParticle?] = Array(repeating: nil, count: 5)

    public override func open(context: EffectTickContext) {
        retained = true
        idleEmitters = Array(repeating: nil, count: 5)
        castEmitters = Array(repeating: nil, count: 5)
        shotEmitters = Array(repeating: nil, count: 5)

        for column in 0..<5 {
            let emitter = STRParticle(position: position)
            emitter.load("servantweapon\\servantweapon_cast\\servantweapon_cast.str")
            emitter.renderMode = .screen
            castEmitters[column] = emitter
        }
    }

    public override func close() {
        idleEmitters = Array(repeating: nil, count: 5)
        castEmitters = Array(repeating: nil, count: 5)
        shotEmitters = Array(repeating: nil, count: 5)
    }

    public func setShoot(column: Int) {
        guard (0..<5).contains(column) else {
            return
        }
        let emitter = STRParticle(position: position)
        emitter.load("servantweapon\\servantweapon_shoot\\servantweapon_shoot.str")
        emitter.renderMode = .screen
        shotEmitters[column] = emitter
    }

    public func setPhantomShot(column: Int) {
        guard (0..<5).contains(column) else {
            return
        }
        let emitter = STRParticle(position: position)
        emitter.load("servant_phantom\\servant_phantom_shot\\servant_phantom_shot.str")
        emitter.renderMode = .screen
        shotEmitters[column] = emitter
    }

    public func setSignShot(column: Int) {
        guard (0..<5).contains(column) else {
            return
        }
        let emitter = STRParticle(position: position)
        emitter.load("servant_sign\\servant_sign_shot\\servant_sign_shot.str")
        emitter.renderMode = .screen
        shotEmitters[column] = emitter
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for column in 0..<5 {
            let worldOffset = ParticleMath.viewOffsetToEffectOffset(
                offsets[column],
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
            let slotPosition = position + worldOffset

            if let idle = idleEmitters[column] {
                idle.position = slotPosition
                idle.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
            }

            if let cast = castEmitters[column] {
                cast.position = slotPosition
                cast.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
                if cast.life < 0 {
                    castEmitters[column] = nil
                    if idleEmitters[column] == nil {
                        let idle = STRParticle(position: slotPosition)
                        idle.load("servantweapon\\servantweapon\\servantweapon.str")
                        idle.isLooping = true
                        idle.renderMode = .screen
                        idleEmitters[column] = idle
                    }
                }
            }

            if let shot = shotEmitters[column] {
                shot.position = slotPosition
                shot.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
                if shot.life < 0 {
                    shotEmitters[column] = nil
                }
            }
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for column in 0..<5 {
            if let payload = idleEmitters[column]?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
            if let payload = castEmitters[column]?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
            if let payload = shotEmitters[column]?.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}
