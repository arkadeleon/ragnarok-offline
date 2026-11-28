//
//  ServantWeaponEffects.swift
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

/// Orbiting billboard Servant Weapon STR array with dynamic add/shoot controls (`ef_dk_servantweapon`).
@MainActor
public final class ServantWeaponNewEffect: ParticleEffect {
    public enum ShotKind: Sendable, Equatable {
        case attack
        case sign
        case phantom
        case demolition
    }

    private struct WeaponSlot {
        var emitter: STRParticle
        let orbitAngleDegrees: Float
        var isCastPhase: Bool
    }

    private var weapons: [WeaponSlot] = []
    private var trails: [WeaponSlot] = []

    public var weaponCount: Int {
        weapons.count
    }

    public override func open(context: EffectTickContext) {
        retained = true
        weapons.removeAll()
        trails.removeAll()
    }

    public override func close() {
        weapons.removeAll()
        trails.removeAll()
    }

    public func addWeapon() {
        guard weapons.count < 5 else {
            return
        }
        var angle = Float(weapons.count) * 72.0 + 90.0
        if angle > 360.0 {
            angle -= 360.0
        }

        let emitter = STRParticle(position: position)
        emitter.load("DRAGON_KNIGHT\\DK_SERVANTWEAPON\\servantweapon_cast\\servantweapon_cast.str")
        emitter.scale = 0.12
        emitter.renderMode = .billboard
        weapons.append(WeaponSlot(emitter: emitter, orbitAngleDegrees: angle, isCastPhase: true))
        events.append(ParticleEffectEvent(kind: .sound, frame: frame, text: "effect\\DK_SERVANTWEAPON.wav"))
    }

    public func shoot(_ kind: ShotKind = .attack) {
        guard let weapon = weapons.popLast() else {
            return
        }
        let path: String
        switch kind {
        case .attack:
            path = "DRAGON_KNIGHT\\DK_SERVANTWEAPON\\servantweapon_shoot\\servantweapon_shoot.str"
        case .sign:
            path = "DRAGON_KNIGHT\\DK_SERVANT_W_SIGN\\servant_sign_shot\\servant_sign_shot.str"
        case .phantom:
            path = "DRAGON_KNIGHT\\DK_SERVANT_W_PHANTOM\\servant_phantom_shot\\servant_phantom_shot.str"
        case .demolition:
            path = "DRAGON_KNIGHT\\DK_SERVANT_W_DEMOL\\servant_demolition_shot\\servant_demolition_shot.str"
        }

        let shot = STRParticle(position: position)
        shot.load(path)
        shot.scale = 0.12
        shot.renderMode = .billboard
        trails.append(WeaponSlot(emitter: shot, orbitAngleDegrees: weapon.orbitAngleDegrees, isCastPhase: false))
        events.append(ParticleEffectEvent(kind: .sound, frame: frame, text: "effect\\DK_SERVANTWEAPON.wav"))
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        for index in weapons.indices {
            weapons[index].emitter.position = orbitPosition(angleDegrees: weapons[index].orbitAngleDegrees)
            weapons[index].emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

            if weapons[index].isCastPhase && weapons[index].emitter.life < 0 {
                let loopEmitter = STRParticle(position: orbitPosition(angleDegrees: weapons[index].orbitAngleDegrees))
                loopEmitter.load("DRAGON_KNIGHT\\DK_SERVANTWEAPON\\servantweapon\\servantweapon.str")
                loopEmitter.isLooping = true
                loopEmitter.scale = 0.12
                loopEmitter.renderMode = .billboard
                weapons[index].emitter = loopEmitter
                weapons[index].isCastPhase = false
            }
        }

        for index in trails.indices {
            trails[index].emitter.position = orbitPosition(angleDegrees: trails[index].orbitAngleDegrees)
            trails[index].emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        trails.removeAll { $0.emitter.life < 0 }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for slot in weapons {
            if let payload = slot.emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        for slot in trails {
            if let payload = slot.emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }

    private func orbitPosition(angleDegrees: Float) -> SIMD3<Float> {
        let radians = angleDegrees / 180.0 * EffectSpace.clientPi
        return SIMD3<Float>(
            position.x + cosf(radians) * 13.0,
            position.y - 10.0,
            position.z + sinf(radians) * 13.0
        )
    }
}
