//
//  SevereRainStormEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/28.
//

import Foundation
import RagnarokCore
import RagnarokRendering
import simd

/// Area rain, crystal storm, starfall, and bombardment STR spawner covering 10 `EffectID`s.
@MainActor
public final class SevereRainStormEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var elapsedFrames: Int = 0

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        elapsedFrames = 0
        if effectID == .ef_ske_twinkling_galaxy {
            retained = true
        }
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        switch effectID {
        case .ef_unk_1752, .ef_cross_rain, .ef_ig_cross_rain:
            return actorExists
        case .ef_new_severerainstorm:
            return elapsedFrames <= 240
        case .ef_diamond_storm:
            return elapsedFrames <= effectLifetime
        case .ef_ske_twinkling_galaxy, .ef_unk_2349, .ef_ske_star_cannon,
             .ef_nw_grenades_dropping, .ef_nw_mission_bombard:
            return actorExists || !emitters.isEmpty
        default:
            return true
        }
    }

    public override func onProcess(context: EffectTickContext) {
        spawnParticles(context: context)

        let galaxyViewOffset: SIMD3<Float>
        if effectID == .ef_ske_twinkling_galaxy {
            galaxyViewOffset = ParticleMath.viewOffsetToEffectOffset(
                SIMD3<Float>(0.2, -13.5, 0.0),
                cameraYawDegrees: context.world.cameraYawDegrees,
                cameraPitchDegrees: context.world.cameraPitchDegrees
            )
        } else {
            galaxyViewOffset = .zero
        }

        for emitter in emitters {
            if effectID == .ef_ske_twinkling_galaxy {
                emitter.position = position + galaxyViewOffset
            }
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
        emitters.removeAll { $0.life < 0 }
        elapsedFrames += 1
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

    private func spawnParticles(context: EffectTickContext) {
        let level = max(1, effectLevel)

        switch effectID {
        case .ef_unk_1752:
            let interval = max(1, 4 - (level + 1) / 2)
            if elapsedFrames % interval == 0 {
                spawnCrystalRain(level: level)
            }

        case .ef_new_severerainstorm:
            if elapsedFrames % 3 == 0 {
                spawnSevereRain(usesMinimalEffects: context.usesMinimalEffects)
            }

        case .ef_diamond_storm:
            if elapsedFrames % 5 == 0 {
                let offsetX = (Float(Int.random(in: 0..<451)) - 225.0) * 0.1
                let offsetZ = (Float(Int.random(in: 0..<451)) - 225.0) * 0.1
                let spawnPos = SIMD3<Float>(position.x + offsetX, position.y, position.z + offsetZ)
                let emitter = STRParticle(position: spawnPos)
                emitter.load("diamond_storm\\diamond_storm\\diamond_storm.str")
                emitter.renderMode = .screen
                emitters.append(emitter)
            }

        case .ef_cross_rain:
            let interval = max(1, 9 - level / 3)
            if elapsedFrames % interval == 0 {
                let ranges = [3, 3, 3, 5, 5, 5, 7, 7, 7, 9]
                let spread = ranges[min(level, 10) - 1] * 50
                let half = Float(spread) * 0.5
                let offsetX = (Float(Int.random(in: 0...(spread))) - half) * 0.1
                let offsetZ = (Float(Int.random(in: 0...(spread))) - half) * 0.1
                let spawnPos = SIMD3<Float>(position.x + offsetX, position.y, position.z + offsetZ)
                let emitter = STRParticle(position: spawnPos)
                emitter.load("crossrain\\cross_rain\\cross_rain.str")
                emitter.renderMode = .screen
                emitters.append(emitter)
            }

        case .ef_ig_cross_rain:
            let interval = max(1, 9 - level / 3)
            if elapsedFrames % interval == 0 {
                let ranges = [3, 3, 3, 5, 5, 5, 7, 7, 7, 9]
                let spread = ranges[min(level, 10) - 1] * 50
                let half = Float(spread) * 0.5
                let offsetX = (Float(Int.random(in: 0...(spread))) - half) * 0.1
                let offsetZ = (Float(Int.random(in: 0...(spread))) - half) * 0.1
                let spawnPos = SIMD3<Float>(position.x + offsetX, position.y - 10.0, position.z + offsetZ)
                let emitter = STRParticle(position: spawnPos)
                emitter.load("IMPERIAL_GUARD\\IG_CROSS_RAIN\\new_crossrain\\new_cross_rain\\new_cross_rain.str")
                emitter.renderMode = .screen
                emitters.append(emitter)
            }

        case .ef_ske_twinkling_galaxy:
            if actorExists && elapsedFrames % 15 == 0 {
                spawnTwinklingGalaxy(index: (elapsedFrames / 15) % 4)
            }

        case .ef_unk_2349:
            if actorExists && elapsedFrames % 18 == 0 {
                spawnGalaxyStar(level: level)
            }

        case .ef_ske_star_cannon:
            if actorExists && elapsedFrames % 18 == 0 {
                spawnStarCannon(level: level)
            }

        case .ef_nw_grenades_dropping:
            if actorExists && elapsedFrames % 15 == 0 {
                spawnGrenades(level: level)
            }

        case .ef_nw_mission_bombard:
            if actorExists && elapsedFrames % 15 == 0 {
                spawnBombardHits()
            }

        default:
            break
        }
    }

    private func spawnCrystalRain(level: Int) {
        let ranges = [11, 13, 15, 17, 19]
        let spread = ranges[min(level, 5) - 1] * 50
        let half = Float(spread) * 0.5
        let offsetX = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let offsetZ = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let spawnPos = SIMD3<Float>(position.x + offsetX, position.y, position.z + offsetZ)

        let bottom = STRParticle(position: spawnPos)
        bottom.load("rain_of_crystal\\rain_of_crystal_attack_bottom\\rain_of_crystal_attack_bottom.str")
        bottom.renderMode = .screen
        emitters.append(bottom)

        let crystal = STRParticle(position: spawnPos)
        crystal.load("rain_of_crystal\\rain_of_crystal_attack\\rain_of_crystal_attack.str")
        crystal.renderMode = .screen
        emitters.append(crystal)

        if Int.random(in: 0..<7) == 0 {
            events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\AG_RAIN_OF_CRYSTAL.wav"))
        }
    }

    private func spawnSevereRain(usesMinimalEffects: Bool) {
        var spawnPos = SIMD3<Float>(position.x, position.y, position.z + 10.0)
        let dx = Float(Int.random(in: 0..<251)) * 0.1
        let dz = Float(Int.random(in: 0..<251)) * 0.1
        spawnPos.x += Int.random(in: 0..<10) >= 5 ? dx : -dx
        spawnPos.z += Int.random(in: 0..<10) >= 5 ? dz : -dz

        let path = usesMinimalEffects
            ? "mineffect\\new_severerainstorm\\new_severerainstorm\\new_severerainstorm.str"
            : "new_severerainstorm\\new_severerainstorm\\new_severerainstorm.str"
        let emitter = STRParticle(position: spawnPos)
        emitter.load(path)
        emitter.renderMode = .screen
        emitters.append(emitter)
    }

    private func spawnTwinklingGalaxy(index: Int) {
        let bottom = STRParticle(position: position)
        bottom.load("SKY_EMPEROR\\SKE_TWINKLING_GALAXY\\twinkling_galaxy_bottom\\ske_twinkling_galaxy_bottom.str")
        bottom.offset = SIMD3<Float>(0.2, -13.5, 0.0)
        bottom.renderMode = .screen
        emitters.append(bottom)

        let star = STRParticle(position: position)
        star.load(String(format: "SKY_EMPEROR\\SKE_TWINKLING_GALAXY\\twinkling_galaxy\\ske_twinkling_galaxy%02d.str", index))
        star.offset = SIMD3<Float>(0.2, -13.5, 0.0)
        star.renderMode = .screen
        emitters.append(star)

        events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\SKY_EMPEROR\\ske_star_cannon.wav"))
    }

    private func spawnStarCannon(level: Int) {
        let ranges = [13, 13, 11, 11, 9]
        let spread = ranges[min(level, 5) - 1] * 50
        let half = Float(spread) * 0.5
        let offsetX = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let offsetZ = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let spawnPos = SIMD3<Float>(position.x + offsetX, position.y - 15.0, position.z + offsetZ)

        let bottom = STRParticle(position: spawnPos)
        bottom.load("SKY_EMPEROR\\SKE_STAR_CANNON\\star_cannon_bottom\\ske_star_cannon_bottom.str")
        bottom.renderMode = .screen
        emitters.append(bottom)

        let main = STRParticle(position: spawnPos)
        main.load("SKY_EMPEROR\\SKE_STAR_CANNON\\star_cannon\\ske_star_cannon.str")
        main.renderMode = .screen
        emitters.append(main)

        events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\SKY_EMPEROR\\ske_star_cannon.wav"))
    }

    private func spawnGalaxyStar(level: Int) {
        let ranges = [13, 13, 11, 11, 9]
        let spread = ranges[min(level, 5) - 1] * 50
        let half = Float(spread) * 0.5
        let offsetX = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let offsetZ = (Float(Int.random(in: 0...spread)) - half) * 0.1
        let spawnPos = SIMD3<Float>(position.x + offsetX, position.y - 15.0, position.z + offsetZ)

        let bottom = STRParticle(position: spawnPos)
        bottom.load("SKY_EMPEROR\\SKE_TWINKLING_GALAXY\\twinkling_galaxy_bottom\\ske_twinkling_galaxy_bottom.str")
        bottom.renderMode = .screen
        emitters.append(bottom)

        let main = STRParticle(position: spawnPos)
        main.load("SKY_EMPEROR\\SKE_TWINKLING_GALAXY\\twinkling_galaxy\\ske_twinkling_galaxy03.str")
        main.renderMode = .screen
        emitters.append(main)

        events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\SKY_EMPEROR\\ske_star_cannon.wav"))
    }

    private func spawnGrenades(level: Int) {
        let ranges = [11, 11, 11, 9, 9]
        let spread = ranges[min(level, 5) - 1] * 50
        let half = Float(spread) * 0.5
        let count = max(1, (level + 1) / 2)

        for _ in 0..<count {
            let offsetX = (Float(Int.random(in: 0...spread)) - half) * 0.1
            let offsetZ = (Float(Int.random(in: 0...spread)) - half) * 0.1
            let spawnPos = SIMD3<Float>(position.x + offsetX, position.y - 15.0, position.z + offsetZ)

            let bottom = STRParticle(position: spawnPos)
            bottom.load("NIGHT_WATCH\\NW_GRENADES_DROPPING\\grenades_dropping_bottom\\grenades_dropping_bottom.str")
            bottom.renderMode = .screen
            emitters.append(bottom)

            let main = STRParticle(position: spawnPos)
            main.load("NIGHT_WATCH\\NW_GRENADES_DROPPING\\grenades_dropping\\grenades_dropping.str")
            main.renderMode = .screen
            emitters.append(main)
        }
    }

    private func spawnBombardHits() {
        for _ in 0..<3 {
            let offsetX = (Float(Int.random(in: 0..<451)) - 225.0) * 0.1
            let offsetZ = (Float(Int.random(in: 0..<451)) - 225.0) * 0.1
            let spawnPos = SIMD3<Float>(position.x + offsetX, position.y - 15.0, position.z + offsetZ)

            let hit = STRParticle(position: spawnPos)
            hit.load("NIGHT_WATCH\\NW_MISSION_BOMBARD\\mission_bombard\\mission_bombard_hit.str")
            hit.scale = Float(Int.random(in: 0..<51) + 50) * 0.01
            hit.renderMode = .screen
            emitters.append(hit)
        }
    }
}

/// Swirling windstorm and arrow barrage STR spawner scaled by skill level (`ef_gale_storm`).
@MainActor
public final class GaleStormEffect: ParticleEffect {
    private var emitters: [STRParticle] = []
    private var cellCount: Int = 5

    public override func open(context: EffectTickContext) {
        emitters.removeAll()
        let table = [5, 5, 5, 5, 7, 7, 7, 9, 9, 11]
        let clampedIndex = max(0, min(max(1, effectLevel) - 1, table.count - 1))
        cellCount = table[clampedIndex]
    }

    public override func close() {
        emitters.removeAll()
    }

    public override func evaluateIsAlive() -> Bool {
        if frame > effectLifetime && emitters.isEmpty {
            return false
        }
        return actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        if frame <= effectLifetime {
            let stormInterval = max(1, 100 / cellCount)
            if frame % stormInterval == 0 {
                spawnStorm()
            }
            let arrowInterval = max(1, 30 / cellCount)
            if frame % arrowInterval == 0 {
                spawnArrow()
            }
        }

        for emitter in emitters {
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

    private func randomCellPosition() -> SIMD3<Float> {
        let span = cellCount * 5
        let offsetX = Float(Int.random(in: 0...span)) - Float(span) * 0.5
        let offsetZ = Float(Int.random(in: 0...span)) - Float(span) * 0.5
        return SIMD3<Float>(position.x + offsetX, position.y, position.z + offsetZ)
    }

    private func spawnStorm() {
        let storm = STRParticle(position: randomCellPosition())
        storm.load("galestorm\\galestorm\\galestorm.str")
        storm.renderMode = .screen
        emitters.append(storm)
    }

    private func spawnArrow() {
        let arrow = STRParticle(position: randomCellPosition())
        arrow.load("galestorm\\galestorm_arrow\\galestorm_arrow.str")
        arrow.renderMode = .screen
        emitters.append(arrow)

        if Int.random(in: 0..<7) == 0 {
            events.append(ParticleEffectEvent(kind: .sound, frame: frame + 1, text: "effect\\WH_GALESTORM.wav"))
        }
    }
}

/// Gravity levitation effect with looping STR aura and target vertical lift (`ef_unk_1201`, `ef_unk_2400`).
@MainActor
public final class GravityControlEffect: ParticleEffect {
    private var emitter: STRParticle?
    private var heightOffset: Float = 0.0
    private let minimumHeightOffset: Float = -20.0
    private weak var lastWorld: (any EffectWorldContext)?

    public override func open(context: EffectTickContext) {
        lastWorld = context.world
        heightOffset = 0.0
        emitter = nil

        switch effectID {
        case .ef_unk_1201:
            let particle = STRParticle(position: position)
            particle.isLooping = true
            particle.load("WL_TELEKINESIS_INTENSE.str")
            particle.renderMode = .screen
            emitter = particle
        case .ef_unk_2400:
            retained = true
        default:
            break
        }
    }

    public override func close() {
        emitter = nil
        if effectID == .ef_unk_1201, let world = lastWorld {
            world.playSound(
                named: K2L("effect\\t_공격력.wav"),
                atWorldPosition: EffectSpace.toWorldPosition(position),
                delay: 0
            )
        }
    }

    public override func evaluateIsAlive() -> Bool {
        actorExists
    }

    public override func onProcess(context: EffectTickContext) {
        lastWorld = context.world
        heightOffset = max(heightOffset - 0.5, minimumHeightOffset)

        if let targetID = ownerObjectID ?? targetObjectID {
            context.world.applyTargetModifier(
                .spriteOffset(SIMD2<Float>(0, -heightOffset), durationTicks: 2),
                to: targetID
            )
        }

        if let emitter {
            emitter.position = position
            emitter.process(assets: context.assets, usesMinimalEffects: context.usesMinimalEffects)
        }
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
