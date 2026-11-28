//
//  MonsterProjectileEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Screen-angle oriented STR projectile shots (`ef_crimsonarrow`, `ef_rhythmshooting_shot`, `ef_frenzy_shot`, `ef_unlucky_rush`, `ef_judgement_cross_shot`).
@MainActor
public final class CrimsonArrowEffect: ParticleEffect {
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        let angle = ParticleMath.screenAngle(
            from: position,
            to: sourcePosition,
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )

        let arrow = STRParticle(position: position)
        arrow.renderMode = .screen

        switch effectID {
        case .ef_crimsonarrow:
            arrow.load("crimsonarrow\\crimsonarrow\\crimsonarrow.str")
            arrow.offset = SIMD3<Float>(0, -13.0, 0)
            arrow.angle = angle
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\AG_CRIMSON_ARROW1.wav"))
        case .ef_rhythmshooting_shot:
            arrow.load("rhythmshooting\\rhythmshooting_shot\\rhythmshooting_shot.str")
            arrow.offset = SIMD3<Float>(0, -8.0, 0)
            arrow.angle = angle + 180.0
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\TR_RHYTHMSHOOTING.wav"))
        case .ef_unlucky_rush:
            arrow.load("unlucky_rush\\unlucky_rush\\unlucky_rush.str")
            arrow.angle = angle
        case .ef_judgement_cross_shot:
            arrow.load("judgement_cross\\judgement_cross_shot\\judgement_cross_shot.str")
            arrow.angle = angle + 180.0
        case .ef_frenzy_shot:
            arrow.load("frenzy_shot\\frenzy_shot\\frenzy_shot.str")
            arrow.offset = SIMD3<Float>(0, -4.0, 0)
            arrow.angle = angle
            events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\ABC_FRENZY_SHOT.wav"))
        default:
            arrow.load("crimsonarrow\\crimsonarrow\\crimsonarrow.str")
            arrow.angle = angle
        }

        emitter = arrow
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
        emitter.position = position + emitter.offset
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

/// Circular orbiting multi-trail hawk boomerang (`ef_hawk_boomerang`).
@MainActor
public final class HawkVumerangEffect: ParticleEffect {
    private let trailCount: Int = 10
    private let angularRange: Double = 6.283184051513672
    private let orbitOffset = SIMD3<Float>(0, -17.0, 0)

    private var emitters: [STRParticle] = []
    private var orbitCenter: SIMD3<Float> = .zero
    private var orbitRadius: Float = 0.0
    private var startAngle: Double = 0.0
    private var elapsedTicks: Int = 0

    public override func open(context: EffectTickContext) {
        elapsedTicks = 0
        let targetPos = position
        let originPos = sourcePosition
        orbitCenter = (originPos + targetPos) * 0.5
        orbitRadius = simd_distance(originPos, targetPos) * 0.5

        if orbitRadius > 0 {
            let ratio = min(max(Double((targetPos.x - orbitCenter.x) / orbitRadius), -1.0), 1.0)
            startAngle = acos(ratio)
            if orbitCenter.z > targetPos.z {
                startAngle = 6.283184 - startAngle
            }
        } else {
            startAngle = 0.0
        }

        let initialDegrees = 360.0 - Float(startAngle) / EffectSpace.clientPi * 180.0
        emitters.removeAll()
        for _ in 0..<trailCount {
            let particle = STRParticle(position: position)
            particle.load("hawkvumerang\\hawkvumerang\\hawkvumerang.str")
            particle.angle = initialDegrees
            particle.isLooping = true
            particle.renderMode = .screen
            emitters.append(particle)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\WH_HAWKBOOMERANG.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        guard !emitters.isEmpty else {
            return
        }

        let particle = emitters.removeLast()
        let elapsedMs = Double(elapsedTicks) * (1000.0 / 60.0)
        let durationMs = max(1.0, Double(effectLifetime * 2))
        var angle = elapsedMs / durationMs * angularRange

        if angle < angularRange {
            angle += startAngle
            if angle > 6.283184 {
                angle -= 6.283184
            }
            particle.angle = 360.0 - Float(angle) / EffectSpace.clientPi * 180.0
            let orbit = orbitCenter + SIMD3<Float>(
                cosf(Float(angle)) * orbitRadius,
                0.0,
                sinf(Float(angle)) * orbitRadius
            )
            particle.position = orbit + orbitOffset
            emitters.insert(particle, at: 0)
        }

        let startIndex = trailCount - emitters.count
        for (offsetIndex, current) in emitters.enumerated() {
            let index = startIndex + offsetIndex
            let alpha = max(0.0, 1.0 - Float(index) / Float(trailCount))
            current.scale = alpha
            current.alpha = alpha
            current.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }

        elapsedTicks += 1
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

/// ACT/SPR missile projectile with job-selectable bullet sprite (`ef_unk_2404`).
@MainActor
public final class SprArrowEffect: ParticleEffect {
    public var delayFrames: Float = 0.0

    private var spriteParticle: SpriteParticle?
    private var launched: Bool = false
    private var isActiveState: Bool = true
    private var startPosition: SIMD3<Float> = .zero
    private var velocity: SIMD3<Float> = .zero
    private var offset = SIMD3<Float>(0, -10.0, 0)
    private var travelSpeedScale: Float = 1.0
    private var heading: Float = 0.0
    private var elapsedTicks: Int = 0

    public func setBulletSprite(name: String) {
        guard let spriteParticle else {
            return
        }
        guard !name.isEmpty else {
            isActiveState = false
            return
        }
        spriteParticle.setSprite(K2L("몬스터\\\(name).spr"))
        spriteParticle.setAction(K2L("몬스터\\\(name).act"))
    }

    public override func open(context: EffectTickContext) {
        let particle = SpriteParticle(position: position, renderOptions: 0x101)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.loopMode = .manual
        particle.setSprite(K2L("몬스터\\skel_archer_arrow.spr"))
        particle.setAction(K2L("몬스터\\skel_archer_arrow.act"))
        spriteParticle = particle

        startPosition = position
        launched = false
        isActiveState = true
        travelSpeedScale = 1.0
        elapsedTicks = 0
    }

    public override func close() {
        spriteParticle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        isActiveState
    }

    public override func onProcess(context: EffectTickContext) {
        guard let spriteParticle else {
            return
        }

        let ticks = Float(elapsedTicks) * (1000.0 / 60.0 / 24.0)
        elapsedTicks += 1
        guard ticks >= delayFrames else {
            return
        }

        if !launched {
            launched = true
            syncSourcePosition(world: context.world)

            let delta = sourcePosition - spriteParticle.position
            velocity = delta * 0.125
            let length = simd_length(delta)
            if length > 0 && length < 40.0 {
                travelSpeedScale = 40.0 / length
                velocity *= travelSpeedScale
            }

            var angle: Float = 0.0
            if delta.x != 0 || delta.z != 0 {
                angle = atan2f(-delta.x, -delta.z) / EffectSpace.clientPi * 180.0
                if angle < 0 {
                    angle += 360.0
                }
            }
            heading = angle

            if length > 0 {
                spriteParticle.position += (delta / length) * 2.5
            }
        }

        spriteParticle.elapsedFrames += 1
        let time = ticks - delayFrames
        if frame > 8,
           let spriteAsset = context.assets?.spriteAsset(
               spritePath: spriteParticle.spritePath,
               actionPath: spriteParticle.actionPath
           ) {
            let lastFrame = max(0, spriteAsset.frameCount(forAction: 0) - 1)
            spriteParticle.frame = min(spriteParticle.frame + 1, lastFrame)
        }

        spriteParticle.angle = heading - context.world.cameraYawDegrees
        spriteParticle.position = startPosition + velocity * time + offset

        if time > 8.0 / travelSpeedScale {
            isActiveState = false
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard launched, let spriteParticle else {
            return
        }
        spriteParticle.render(into: &collector, assets: assets)
    }
}

/// Four-wave staggered flying stem spear sprite volley (`ef_unk_1100`).
@MainActor
public final class StemSpearEffect: ParticleEffect {
    private struct SpearState {
        let particle: SpriteParticle
        let directionDegrees: Float
        let stepSpeed: Float
        var travelled: SIMD3<Float>
    }

    private var spears: [SpearState] = []

    public override func open(context: EffectTickContext) {
        effectLifetime = 16
        let dx = sourcePosition.x - position.x
        let dz = sourcePosition.z - position.z
        var angle = atan2f(dx, -dz) / EffectSpace.clientPi * 180.0
        if angle < 0 {
            angle += 360.0
        }
        var heading = 180.0 - angle
        if heading < 0 {
            heading += 360.0
        }
        let distance = hypotf(dx, dz)
        let stepSpeed = distance / Float(effectLifetime)

        for index in 0..<4 {
            let particle = SpriteParticle(position: position, renderOptions: 0x101)
            particle.effectID = effectID
            particle.columnIndex = index
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.setSprite(K2L("이팩트\\sv_stemspear\\sv_stemspear.spr"))
            particle.setAction(K2L("이팩트\\sv_stemspear\\sv_stemspear.act"))
            particle.elapsedFrames = -(effectLifetime / 4) * index

            spears.append(SpearState(
                particle: particle,
                directionDegrees: heading,
                stepSpeed: stepSpeed,
                travelled: .zero
            ))
        }
    }

    public override func close() {
        spears.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        spears.contains { $0.particle.elapsedFrames < effectLifetime }
    }

    public override func onProcess(context: EffectTickContext) {
        let yaw = context.world.cameraYawDegrees

        for index in spears.indices {
            let particle = spears[index].particle
            if particle.elapsedFrames >= 0 {
                syncSourcePosition(world: context.world)
                particle.angle = spears[index].directionDegrees - yaw

                let delta = sourcePosition - position
                let length = simd_length(delta)
                if length > 0 {
                    spears[index].travelled += (delta / length) * spears[index].stepSpeed
                }

                particle.position = SIMD3<Float>(
                    position.x + spears[index].travelled.x,
                    position.y - 10.0,
                    position.z + spears[index].travelled.z
                )

                if frame >= 10 {
                    particle.alpha = UInt8(clamping: Int(particle.alpha) - 40)
                }
                particle.advanceFrame(assets: context.assets)
            }
            particle.elapsedFrames += 1
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for spear in spears {
            if spear.particle.elapsedFrames > 0 && spear.particle.elapsedFrames < effectLifetime {
                spear.particle.render(into: &collector, assets: assets)
            }
        }
    }
}

/// Charging savage spirit sprite projectile (`ef_unk_1128`).
@MainActor
public final class SvgSpiritEffect: ParticleEffect {
    private var emitter: SpriteParticle?
    private var directionDegrees: Float = 0.0
    private var stepSpeed: Float = 0.0
    private var travelled: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        effectLifetime = 16
        let dx = sourcePosition.x - position.x
        let dz = sourcePosition.z - position.z
        var angle = atan2f(dx, -dz) / EffectSpace.clientPi * 180.0
        if angle < 0 {
            angle += 360.0
        }
        angle = 180.0 - angle
        if angle < 0 {
            angle += 360.0
        }
        directionDegrees = angle
        stepSpeed = hypotf(dx, dz) / Float(effectLifetime)
        travelled = .zero

        let particle = SpriteParticle(position: position, renderOptions: 0x101)
        particle.effectID = effectID
        particle.columnIndex = 0
        particle.rowIndex = 0
        particle.groupIndex = 1
        particle.setSprite(K2L("몬스터\\svg_spirit.spr"))
        particle.setAction(K2L("몬스터\\svg_spirit.act"))
        emitter = particle
    }

    public override func close() {
        emitter = nil
    }

    public override func evaluateIsAlive() -> Bool {
        guard let emitter else {
            return false
        }
        return emitter.elapsedFrames < effectLifetime
    }

    public override func onProcess(context: EffectTickContext) {
        guard let emitter else {
            return
        }

        if emitter.elapsedFrames >= 0 {
            syncSourcePosition(world: context.world)
            emitter.angle = directionDegrees - context.world.cameraYawDegrees

            let delta = sourcePosition - position
            let length = simd_length(delta)
            if length > 0 {
                travelled += (delta / length) * stepSpeed
            }

            emitter.position = SIMD3<Float>(
                position.x + travelled.x,
                position.y - 10.0,
                position.z + travelled.z
            )

            if frame >= 10 {
                emitter.alpha = UInt8(clamping: Int(emitter.alpha) - 40)
            }
            emitter.advanceFrame(assets: context.assets)
        }

        emitter.elapsedFrames += 1
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        guard let emitter,
              emitter.elapsedFrames > 0,
              emitter.elapsedFrames < effectLifetime else {
            return
        }
        emitter.render(into: &collector, assets: assets)
    }
}
