//
//  MonsterCombatEffects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokRendering
import simd

/// Three-phase red/blue Curse of Cube STR controller (`ef_npc_curse_of_red_cube`, `ef_npc_curse_of_blue_cube`).
@MainActor
public final class CurseOfCubeEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var spawnPhase: Int = 0

    public override func open(context: EffectTickContext) {
        retained = true
        emitters.removeAll()
        spawnStart()
        spawnPhase = emitters.isEmpty ? 0 : 1
    }

    public override func close() {
        emitters.removeAll()
    }

    public func restartWithShock() {
        emitters.removeAll()
        spawnShock()
        spawnPhase = 3
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists && !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let viewOffset = ParticleMath.viewOffsetToEffectOffset(
            SIMD3<Float>(0.0, -10.0, 0.0),
            cameraYawDegrees: context.world.cameraYawDegrees,
            cameraPitchDegrees: context.world.cameraPitchDegrees
        )
        let shifted = position + viewOffset

        for emitter in emitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }

        if spawnPhase == 1 && emitters.isEmpty {
            spawnLoop()
            if !emitters.isEmpty {
                spawnPhase = 2
            }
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

    private func spawnStart() {
        let prefix = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_cube\\npc_cur_b_cube"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_cube\\npc_cur_r_cube"

        let bottom = STRParticle(position: position)
        bottom.load("\(prefix)_bottom_start.str")
        bottom.renderMode = .screen

        let cube = STRParticle(position: position)
        cube.load("\(prefix)_start.str")
        cube.renderMode = .screen

        emitters = [bottom, cube]
    }

    private func spawnLoop() {
        let prefix = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_cube\\npc_cur_b_cube"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_cube\\npc_cur_r_cube"

        let bottom = STRParticle(position: position)
        bottom.load("\(prefix)_bottom_loop.str")
        bottom.isLooping = true
        bottom.renderMode = .screen

        let cube = STRParticle(position: position)
        cube.load("\(prefix)_loop.str")
        cube.isLooping = true
        cube.renderMode = .screen

        emitters = [bottom, cube]
    }

    private func spawnShock() {
        let path = (effectID == .ef_npc_curse_of_blue_cube)
            ? "NPC_CURSE_OF_BLUE_CUBE\\npc_cur_b_shock\\npc_cur_b_shock.str"
            : "NPC_CURSE_OF_RED_CUBE\\npc_cur_r_shock\\npc_cur_r_shock.str"

        let shock = STRParticle(position: position)
        shock.load(path)
        shock.renderMode = .screen
        emitters = [shock]
    }
}

/// Rotating 21-segment tapered cast cylinder (`ef_unk_2077`).
@MainActor
public final class CylinderEffect: ParticleEffect {
    private var segments: [Particle] = []

    public override func open(context: EffectTickContext) {
        segments.removeAll()
        for col in 0..<21 {
            let particle = Particle(position: position)
            particle.effectID = effectID
            particle.columnIndex = col
            particle.rowIndex = 0
            particle.groupIndex = 1
            particle.angleY = 0.0
            if effectID == .ef_unk_2077 {
                particle.setTexture("effect\\nipelheim\\nipelheim_cast\\nip_cast.tga")
                particle.scale = 4.5
                particle.animationParameter = 25.0
                particle.sourceBlend = EffectBlendFactor.sourceAlpha.rawValue
                particle.destinationBlend = EffectBlendFactor.oneMinusSourceAlpha.rawValue
            }
            segments.append(particle)
        }
    }

    public override func close() {
        segments.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !isFinished
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = Float(70.0) / 180.0 * EffectSpace.clientPi
        let stepAngle: Float = 0.29919925

        for particle in segments {
            particle.position = position
            let radius = particle.scale
            let height = particle.animationParameter
            let baseAngle = particle.angleY
            let start = Float(particle.columnIndex) * stepAngle + baseAngle
            let end = start + stepAngle

            let frontBottom = SIMD3<Float>(cosf(start) * radius, 0.0, sinf(start) * radius)
            let frontTop = SIMD3<Float>(
                frontBottom.x + cosf(pitchRadians) * height * cosf(start),
                -sinf(pitchRadians) * height,
                frontBottom.z + cosf(pitchRadians) * height * sinf(start)
            )
            let backBottom = SIMD3<Float>(cosf(end) * radius, 0.0, sinf(end) * radius)
            let backTop = SIMD3<Float>(
                backBottom.x + cosf(pitchRadians) * height * cosf(end),
                -sinf(pitchRadians) * height,
                backBottom.z + cosf(pitchRadians) * height * sinf(end)
            )

            particle.localVertices = (frontTop, backTop, frontBottom, backBottom)
            particle.angleY = baseAngle + 0.052359872
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        for particle in segments {
            let col = particle.columnIndex
            particle.render(
                into: &collector,
                world: world,
                assets: assets,
                usesTransformDirectly: false,
                uvTop: 0.0,
                uvBottom: 1.0,
                uvLeft: Float(col) / 21.0,
                uvRight: Float(col + 1) / 21.0
            )
        }
    }
}

/// Two-stage Shadow Cross Dancing Knife STR effect (`ef_dancing_knife`).
@MainActor
public final class DancingKnifeEffect: ParticleEffect {
    private var firstEmitters: [STRParticle] = []
    private var secondEmitters: [STRParticle] = []
    private var spawnedSecond: Bool = false

    public override func open(context: EffectTickContext) {
        firstEmitters.removeAll()
        secondEmitters.removeAll()
        spawnedSecond = false

        let bottom = STRParticle(position: position)
        bottom.load("dancing_knife\\dancing_knife_bottom\\dancing_knife_skill_bottom_01.str")
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("dancing_knife\\dancing_knife\\dancing_knife_skill_01.str")
        main.renderMode = .screen

        firstEmitters = [bottom, main]
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\SHC_DANCING_KNIFE.wav"))
    }

    public override func close() {
        firstEmitters.removeAll()
        secondEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let shifted = SIMD3<Float>(position.x, position.y - 12.0, position.z)

        for emitter in firstEmitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        firstEmitters.removeAll { $0.life < 0 }

        if firstEmitters.isEmpty && !spawnedSecond {
            spawnedSecond = true
            let bottom = STRParticle(position: shifted)
            bottom.load("dancing_knife\\dancing_knife_bottom\\dancing_knife_skill_bottom_02.str")
            bottom.isLooping = true
            bottom.renderMode = .screen

            let main = STRParticle(position: shifted)
            main.load("dancing_knife\\dancing_knife\\dancing_knife_skill_02.str")
            main.isLooping = true
            main.renderMode = .screen

            secondEmitters = [bottom, main]
        }

        for emitter in secondEmitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for emitter in firstEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        for emitter in secondEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}

/// Dual-layer Eternal Slash STR strike (`ef_eternal_slash`).
@MainActor
public final class EternalSlashAttackEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        let bottom = STRParticle(position: position)
        bottom.load("eternal_slash\\eternal_slash_bottom\\eternal_slash_bottom.str")
        bottom.offset = SIMD3<Float>(0.0, -13.0, 0.0)
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("eternal_slash\\eternal_slash\\eternal_slash.str")
        main.offset = SIMD3<Float>(0.0, -13.0, 0.0)
        main.renderMode = .screen

        emitters = [bottom, main]
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        for emitter in emitters {
            emitter.position = position + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }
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

/// Falling feather STR dash effect (`ef_fallen_angel`).
@MainActor
public final class FallenAngelEffect: ParticleEffect {
    private var emitter: STRParticle?
    private var startPosition: SIMD3<Float> = .zero

    public override func open(context: EffectTickContext) {
        startPosition = position
        let particle = STRParticle(position: position)
        particle.load("RL_fallen_angel\\Penne.str")
        particle.renderMode = .screen
        emitter = particle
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
        let dx = startPosition.x - position.x
        let dz = startPosition.z - position.z
        let length = hypotf(dx, dz)
        if length > 0 {
            let inv = 1.0 / length
            emitter.position.x += dx * inv * 0.09
            emitter.position.z += dz * inv * 0.09
        }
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

/// Ground floral base paired with 15 staggered flare bursts (`ef_floral_flare_road`).
@MainActor
public final class FloralFlareRoadEffect: ParticleEffect {
    private var baseEmitter: STRParticle?
    private var flareEmitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        flareEmitters.removeAll()

        let base = STRParticle(position: position)
        base.load("froral_flareroad\\froral_flareroad_bottom\\froral_flareroad_bottom.str")
        base.renderMode = .screen
        baseEmitter = base

        var delay = 0
        while delay < 4500 {
            let distX = Float(Int.random(in: 0..<20))
            let angleX = Int.random(in: 0..<360)
            let distZ = Float(Int.random(in: 0..<20))
            let angleZ = Int.random(in: 0..<360)
            let flarePos = SIMD3<Float>(
                position.x + EffectSpace.sine(degrees: angleX) * distX,
                position.y,
                position.z + EffectSpace.cosine(degrees: angleZ) * distZ
            )

            let flare = STRParticle(position: flarePos)
            flare.load("froral_flareroad\\froral_flareroad\\froral_flareroad.str")
            flare.delayMilliseconds = delay
            flare.renderMode = .screen
            flareEmitters.append(flare)

            events.append(ParticleEffectEvent(kind: .sound, frame: delay / 16, text: "effect\\AG_ALL_BLOOM.wav"))
            delay += 300
        }
    }

    public override func close() {
        baseEmitter = nil
        flareEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        baseEmitter?.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        for emitter in flareEmitters {
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        flareEmitters.removeAll { $0.life < 0 }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        if let baseEmitter,
           let payload = baseEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            payloads.append(payload)
        }
        for emitter in flareEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}

/// Cycling electric plasma blast billboards (`ef_thunder_plazma_blast`).
@MainActor
public final class JupitelThunderHitEffect: ParticleEffect {
    private var textures: [String] = []
    private var sparkParticle: Particle?
    private var hitParticle: Particle?
    private var textureIndex: Int = 0

    public override func open(context: EffectTickContext) {
        effectLifetime = 250
        textures.removeAll()
        sparkParticle = nil
        hitParticle = nil
        textureIndex = 0

        if effectID != .ef_thunder_plazma_blast {
            let spark = Particle(position: position)
            spark.setTexture("effect\\thunder_pang.bmp")
            sparkParticle = spark
        }

        textures = [
            "effect\\thunder_plazma_blast_a.bmp",
            "effect\\thunder_plazma_blast_b.bmp",
            "effect\\thunder_ball_d.bmp",
            "effect\\thunder_ball_e.bmp",
            "effect\\thunder_ball_f.bmp",
        ]

        let hit = Particle(position: position)
        hit.elapsedFrames = -10
        hit.scale = 7.5
        hit.setTexture(textures[0])
        hitParticle = hit
    }

    public override func close() {
        sparkParticle = nil
        hitParticle = nil
    }

    public override func evaluateIsAlive() -> Bool {
        if effectID != .ef_thunder_plazma_blast {
            return ownerObjectID == nil || !isFinished
        }
        return actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        let pitchRadians = context.world.cameraPitchDegrees / 180.0 * EffectSpace.clientPi
        let rotX = EffectSpace.rotationX(radians: pitchRadians)
        let elevated = SIMD3<Float>(position.x, position.y - 5.0, position.z)

        if let sparkParticle {
            sparkParticle.elapsedFrames += 1
            if sparkParticle.elapsedFrames >= 0 {
                if sparkParticle.elapsedFrames == 10 {
                    sparkParticle.elapsedFrames = -10
                } else {
                    let scale = Float(sparkParticle.elapsedFrames) * 2.5
                    sparkParticle.scale = scale
                    sparkParticle.transform = rotX * ParticleMath.makeScaleMatrix(scale, scale, 1.0)
                    sparkParticle.position = elevated
                }
            }
        }

        if let hitParticle, !textures.isEmpty {
            hitParticle.elapsedFrames += 1
            if hitParticle.elapsedFrames >= 0 {
                textureIndex = (textureIndex + 1) % textures.count
                hitParticle.setTexture(textures[textureIndex])
                hitParticle.transform = rotX * ParticleMath.makeScaleMatrix(hitParticle.scale, hitParticle.scale, 1.0)
                hitParticle.position = elevated
            }
        }
    }

    public override func collectParticles(
        into collector: inout EffectPrimitiveBatchCollector,
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) {
        if let sparkParticle, sparkParticle.elapsedFrames >= 0 {
            sparkParticle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
        if let hitParticle, hitParticle.elapsedFrames >= 0 {
            hitParticle.render(into: &collector, world: world, assets: assets, usesTransformDirectly: false)
        }
    }
}

/// Dual-layer Cardinal Petitio STR impact with camera quake (`ef_petitio`).
@MainActor
public final class PetitioEffect: ParticleEffect {
    private var emitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        let bottom = STRParticle(position: position)
        bottom.load("petitio\\petitio_bottom\\petitio_bottom.str")
        bottom.renderMode = .screen

        let main = STRParticle(position: position)
        main.load("petitio\\petitio\\petitio.str")
        main.renderMode = .screen

        emitters = [bottom, main]
        events.append(ParticleEffectEvent(kind: .quake, frame: 6))
        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\CD_PETITIO.wav"))
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        !emitters.isEmpty
    }

    public override func onProcess(context: EffectTickContext) {
        let shifted = SIMD3<Float>(position.x, position.y - 12.0, position.z)
        for emitter in emitters {
            emitter.position = shifted
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }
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

/// Looping target ring paired with 40 staggered Cardinal storm strikes (`ef_pneumaticus_procella`).
@MainActor
public final class PneumaticusProcellaEffect: ParticleEffect {
    private var targetEmitter: STRParticle?
    private var strikeEmitters: [STRParticle] = []

    public override func open(context: EffectTickContext) {
        strikeEmitters.removeAll()

        let baseScale: Float
        switch effectLevel {
        case 1...3:
            baseScale = 0.6
        case 4...6:
            baseScale = 0.8
        case 10:
            baseScale = 1.2
        default:
            baseScale = 1.0
        }

        let target = STRParticle(position: position)
        target.load("pneumaticusprocella\\pneumaticusprocella_target\\pneumaticusprocella_target.str")
        target.isLooping = true
        target.scale = baseScale
        target.renderMode = .screen
        targetEmitter = target

        let spreadScale = baseScale + 0.6
        let offsetsX: [Float] = [-12.0, -6.0, 0.0, 0.0, 6.0, 12.0]
        let offsetsZ: [Float] = [-12.0, -10.0, -6.0, -4.0, 0.0, 4.0, 6.0, 10.0, 12.0]

        for index in 0..<40 {
            let x = spreadScale * offsetsX[Int.random(in: 0..<offsetsX.count)]
            let z = spreadScale * offsetsZ[Int.random(in: 0..<offsetsZ.count)]
            let delay = Int.random(in: 0..<200) + (index + (index / 10) * 20) * 100
            let variant = max(1, Int.random(in: 0..<4))

            let strike = STRParticle(position: position)
            strike.load("pneumaticusprocella\\pneumaticusprocella\\pneumaticusprocella_\(variant).str")
            strike.delayMilliseconds = delay
            strike.offset = SIMD3<Float>(x, -25.0, z)
            strike.renderMode = .screen
            strikeEmitters.append(strike)
        }

        events.append(ParticleEffectEvent(kind: .sound, frame: 0, text: "effect\\CD_PNEUMATICUS_PROCELLA.wav"))
    }

    public override func close() {
        targetEmitter = nil
        strikeEmitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        targetEmitter?.position = position
        targetEmitter?.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)

        for emitter in strikeEmitters {
            emitter.position = position + emitter.offset
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        strikeEmitters.removeAll { $0.life < 0 }
    }

    public override func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore?
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        if let targetEmitter,
           let payload = targetEmitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
            payloads.append(payload)
        }
        for emitter in strikeEmitters {
            if let payload = emitter.makeRenderPayload(fog: fog, modelMatrix: modelMatrix, world: world) {
                payloads.append(payload)
            }
        }
        return payloads
    }
}

/// Cycling angled hit-slash STR for Second Faith / Second Judgement (`ef_second_faith_hit`, `ef_second_judgement`).
@MainActor
public final class RandomHitEffect: ParticleEffect {
    private static var nextVariantIndex: Int = 0
    private var emitter: STRParticle?

    public override func open(context: EffectTickContext) {
        let offsetsX: [Float] = [0.0, 4.0, -4.0]
        let offsetsY: [Float] = [-7.0, -6.0, -5.0]
        let angles: [Float] = [0.0, 320.0, 40.0]

        let index = Self.nextVariantIndex
        Self.nextVariantIndex = (index >= 2) ? 0 : (index + 1)

        let path: String
        switch effectID {
        case .ef_second_faith_hit:
            path = "4ig_secondfalth\\secondfalth_hit\\secondfalth_hit.str"
        case .ef_second_judgement:
            path = "4iq_secondjudgement\\secondjudgement\\secondjudgement.str"
        default:
            return
        }

        let particle = STRParticle(position: position)
        particle.load(path)
        particle.angle = angles[index]
        particle.offset = SIMD3<Float>(offsetsX[index], offsetsY[index], 0.0)
        particle.delayMilliseconds = index * 200
        particle.renderMode = .screen
        emitter = particle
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
