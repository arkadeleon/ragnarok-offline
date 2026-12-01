//
//  ParticleEffectTests.swift
//  RagnarokEffectsTests
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import simd
import Testing
@testable import RagnarokEffects
@testable import RagnarokScript

private final class EventTestParticleEffect: ParticleEffect {
    var openCount: Int = 0
    var closeCount: Int = 0
    var processCount: Int = 0

    override func open(context: EffectTickContext) {
        openCount += 1
        events = [
            ParticleEffectEvent(kind: .sound, frame: 0, argument: -5.0, text: "effect\\test_sound.wav"),
            ParticleEffectEvent(kind: .quake, frame: 2),
        ]
    }

    override func onProcess(context: EffectTickContext) {
        processCount += 1
    }

    override func close() {
        closeCount += 1
    }
}

@MainActor
struct ParticleEffectTests {
    @Test func particleEffectLifecycleAndEventTimeline() {
        let world = RecordingWorldContext()
        world.targets[42] = EffectTargetState(
            objectID: 42,
            worldPosition: SIMD3<Float>(2, 0, -3),
            headHeight: 2.0
        )

        let request = EffectSpawnRequest(
            effectID: .ef_emitter,
            worldPosition: .zero,
            ownerObjectID: 42,
            duration: 0.05
        )
        let effect = EventTestParticleEffect(request: request)
        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )

        effect.tick(context: context)
        #expect(effect.openCount == 1)
        #expect(effect.processCount == 1)
        #expect(effect.frame == 1)
        #expect(effect.position == EffectSpace.toEffectPosition(SIMD3<Float>(2, 0, -3)))
        #expect(world.playedSoundNames == ["effect\\test_sound.wav"])
        #expect(world.shakeCount == 0)

        effect.tick(context: context)
        effect.tick(context: context)
        #expect(effect.openCount == 1)
        #expect(effect.processCount == 3)
        #expect(world.shakeCount == 1)
        #expect(effect.isFinished)

        world.targets.removeValue(forKey: 42)
        effect.tick(context: context)
        #expect(!effect.actorExists)
        #expect(!effect.isAlive)

        effect.stop()
        #expect(effect.closeCount == 1)
        effect.stop()
        #expect(effect.closeCount == 1)
    }

    @Test func particleQuadRenderBillboardAndWorldSpace() {
        let world = RecordingWorldContext()
        world.cameraYawDegrees = 45

        let particle = Particle(position: SIMD3<Float>(10, -5, 20))
        particle.setColor(255, 128, 64)
        particle.alpha = 200
        particle.transform = ParticleMath.makeScaleMatrix(4, 4, 1)

        var collector = EffectPrimitiveBatchCollector(fog: Fog(), modelMatrix: matrix_identity_float4x4)
        particle.render(into: &collector, world: world, assets: nil, usesTransformDirectly: false)
        particle.render(into: &collector, world: world, assets: nil, usesTransformDirectly: true)

        #expect(collector.batches.count == 1)
        #expect(collector.batches[0].vertices.count == 12)
        for vertex in collector.batches[0].vertices {
            #expect(vertex.position.x.isFinite)
            #expect(vertex.position.y.isFinite)
            #expect(vertex.position.z.isFinite)
        }
    }

    @Test func particleMathRandomHelpersStayWithinBounds() {
        for _ in 0..<50 {
            let value = ParticleMath.randomRange(-2.5, 3.5)
            #expect(value >= -2.5 && value <= 3.5)

            let point = ParticleMath.randomDiscPoint(center: SIMD3<Float>(10, -4, 20), radius: 5.0)
            let dx = point.x - 10
            let dz = point.z - 20
            #expect(hypotf(dx, dz) <= 5.001)
            #expect(point.y == -4)
        }
    }

    @Test func emitterAndAnimatedEmitterEmitAndRetire() {
        let world = RecordingWorldContext()
        let manager = EffectManager()

        let emitterRequest = EffectSpawnRequest(
            effectID: .ef_emitter,
            worldPosition: SIMD3<Float>(0, 0, 0)
        )
        let emitterID = manager.spawn(emitterRequest)
        #expect(emitterID != nil)

        for _ in 0..<30 {
            manager.stepOneTick(world: world)
        }

        let payloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
        #expect(!payloads.isEmpty)
        #expect(payloads.allSatisfy { !$0.vertices.isEmpty })

        if let emitter = manager.activeEffects.first as? EmitterEffect {
            let hasActiveParticle = emitter.particles.contains(where: \.active)
            #expect(hasActiveParticle)
            emitter.duration = 1
            for particle in emitter.particles {
                particle.active = false
            }
            #expect(!emitter.isAlive)
        } else {
            Issue.record("Expected EmitterEffect instance for .ef_emitter")
        }

        let animatedManager = EffectManager()
        let animatedID = animatedManager.spawn(
            EffectSpawnRequest(effectID: .ef_animated_emitter, worldPosition: .zero)
        )
        #expect(animatedID != nil)
        for _ in 0..<90 {
            animatedManager.stepOneTick(world: world)
        }
        let animatedPayloads = animatedManager.collectPrimitivePayloads(fog: Fog(), world: world)
        #expect(!animatedPayloads.isEmpty)
    }

    @Test func rangeEffectsEmitFiniteGeometry() {
        let world = RecordingWorldContext()
        world.terrainYInEffectSpace = -2.0
        let manager = EffectManager()

        _ = manager.spawn(
            EffectSpawnRequest(
                effectID: .ef_ko_makibishi,
                worldPosition: .zero,
                parameters: [1]
            )
        )
        _ = manager.spawn(
            EffectSpawnRequest(
                effectID: .ef_kg_kagehumi,
                worldPosition: SIMD3<Float>(2, 0, 2)
            )
        )

        manager.stepOneTick(world: world)
        let payloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
        let totalVertices = payloads.reduce(0) { $0 + $1.vertices.count }
        // 3x3 = 9 cells (54 vertices) + 1 square range quad (6 vertices) = 60 vertices.
        #expect(totalVertices == 60)
    }

    @Test func registryAllBuiltInParticleEffectsSmokeTest() {
        let supportedIDs = ParticleEffectRegistry.supportedEffectIDs
        #expect(supportedIDs.count == 215)

        for effectID in supportedIDs {
            #expect(EffectManager.hasBuiltInDefinition(for: effectID))

            let world = RecordingWorldContext()
            world.targets[1] = EffectTargetState(
                objectID: 1,
                worldPosition: .zero,
                headHeight: 2.0
            )
            world.targets[2] = EffectTargetState(
                objectID: 2,
                worldPosition: SIMD3<Float>(-5, 0, -5),
                headHeight: 2.0
            )
            let manager = EffectManager()
            let request = EffectSpawnRequest(
                effectID: effectID,
                worldPosition: .zero,
                sourceWorldPosition: SIMD3<Float>(-5, 0, -5),
                ownerObjectID: 1,
                targetObjectID: 1,
                sourceObjectID: 2
            )
            let spawnedID = manager.spawn(request)
            #expect(spawnedID != nil, "Failed to spawn \(effectID)")

            for _ in 0..<65 {
                manager.stepOneTick(world: world)
            }

            let primitivePayloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
            for payload in primitivePayloads {
                for vertex in payload.vertices {
                    #expect(vertex.position.x.isFinite)
                    #expect(vertex.position.y.isFinite)
                    #expect(vertex.position.z.isFinite)
                }
            }
            _ = manager.collectSTRPayloads(fog: Fog(), world: world)
        }
    }

    @Test func particleMathAnglesAndViewOffsetRoundTrip() {
        #expect(abs(ParticleMath.directionAngle(dx: 1, dz: 0) - 0) < 0.01)
        #expect(abs(ParticleMath.directionAngle(dx: 0, dz: 1) - 90) < 0.01)
        #expect(abs(ParticleMath.directionAngle(dx: -1, dz: 0) - 180) < 0.01)
        #expect(abs(ParticleMath.directionAngle(dx: 0, dz: -1) - 270) < 0.01)

        let viewOffset = SIMD3<Float>(3.0, -10.0, 2.5)
        let effectOffset = ParticleMath.viewOffsetToEffectOffset(
            viewOffset,
            cameraYawDegrees: 35,
            cameraPitchDegrees: 45
        )
        let roundTrip = ParticleMath.effectDeltaToViewSpace(
            effectOffset,
            cameraYawDegrees: 35,
            cameraPitchDegrees: 45
        )
        #expect(abs(roundTrip.x - viewOffset.x) < 0.001)
        #expect(abs(roundTrip.y - viewOffset.y) < 0.001)
        #expect(abs(roundTrip.z - viewOffset.z) < 0.001)

        let angleRight = ParticleMath.screenAngle(
            from: .zero,
            to: SIMD3<Float>(10, 0, 0),
            cameraYawDegrees: 0,
            cameraPitchDegrees: 0
        )
        #expect(abs(angleRight - 0) < 0.01)
    }

    @Test func strParticleDelayAndUnregisteredProjectileSmokeTest() {
        let particle = STRParticle(position: .zero)
        particle.load("test.str")
        particle.delayMilliseconds = 32
        particle.process(assets: nil, usesMinimalEffects: false)
        #expect(particle.delayMilliseconds == 16)
        particle.process(assets: nil, usesMinimalEffects: false)
        #expect(particle.delayMilliseconds == 0)

        let world = RecordingWorldContext()
        world.targets[1] = EffectTargetState(objectID: 1, worldPosition: .zero, headHeight: 2.0)
        world.targets[2] = EffectTargetState(objectID: 2, worldPosition: SIMD3<Float>(-5, 0, -5), headHeight: 2.0)

        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )

        let arrowRequest = EffectSpawnRequest(
            effectID: .ef_none,
            worldPosition: .zero,
            sourceWorldPosition: SIMD3<Float>(-5, 0, -5),
            ownerObjectID: 1,
            sourceObjectID: 2
        )
        let arrow = ArrowEffect(request: arrowRequest)
        for _ in 0..<20 {
            arrow.tick(context: context)
        }
        #expect(arrow.sourcePosition == EffectSpace.toEffectPosition(SIMD3<Float>(-5, 0, -5)))

        let volcano = VolcanoEffect(request: arrowRequest)
        for _ in 0..<20 {
            volcano.tick(context: context)
        }
        var collector = EffectPrimitiveBatchCollector(fog: Fog(), modelMatrix: matrix_identity_float4x4)
        arrow.collectPrimitiveBatches(into: &collector, fog: Fog(), modelMatrix: matrix_identity_float4x4, world: world)
        volcano.collectPrimitiveBatches(into: &collector, fog: Fog(), modelMatrix: matrix_identity_float4x4, world: world)
        for batch in collector.batches {
            for vertex in batch.vertices {
                #expect(vertex.position.x.isFinite)
                #expect(vertex.position.y.isFinite)
                #expect(vertex.position.z.isFinite)
            }
        }
    }

    @Test func unregisteredAOEAndWhirlwindEffectsSmokeTest() {
        let world = RecordingWorldContext()
        world.targets[1] = EffectTargetState(objectID: 1, worldPosition: .zero, headHeight: 2.0)
        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )
        let request = EffectSpawnRequest(
            effectID: .ef_none,
            worldPosition: .zero,
            ownerObjectID: 1
        )

        let effects: [ParticleEffect] = [
            StormGustEffect(request: request),
            ElectricEffect(request: request),
            RotateBgEffect(request: request),
            SphereWindEffect(request: request),
            SphereWind2Effect(request: request),
        ]

        var collector = EffectPrimitiveBatchCollector(fog: Fog(), modelMatrix: matrix_identity_float4x4)
        for effect in effects {
            for _ in 0..<30 {
                effect.tick(context: context)
            }
            effect.collectPrimitiveBatches(
                into: &collector,
                fog: Fog(),
                modelMatrix: matrix_identity_float4x4,
                world: world
            )
        }

        #expect(!collector.batches.isEmpty)
        for batch in collector.batches {
            for vertex in batch.vertices {
                #expect(vertex.position.x.isFinite)
                #expect(vertex.position.y.isFinite)
                #expect(vertex.position.z.isFinite)
            }
        }
    }

    @Test func particleEffectsOpenedOnFirstTickRemainAlive() {
        let effectIDs: [EffectID] = [
            .ef_unk_1099,
            .ef_unk_1106,
            .ef_violentquake,
            .ef_hn_jupitel_thunder_storm,
        ]

        for effectID in effectIDs {
            let world = RecordingWorldContext()
            world.targets[1] = EffectTargetState(objectID: 1, worldPosition: .zero, headHeight: 2.0)
            world.targets[2] = EffectTargetState(objectID: 2, worldPosition: SIMD3<Float>(-5, 0, -5), headHeight: 2.0)
            let manager = EffectManager()
            let request = EffectSpawnRequest(
                effectID: effectID,
                worldPosition: .zero,
                sourceWorldPosition: SIMD3<Float>(-5, 0, -5),
                ownerObjectID: 1,
                targetObjectID: 1,
                sourceObjectID: 2
            )

            let spawnedID = manager.spawn(request)
            #expect(spawnedID != nil)
            #expect(manager.activeEffects.count == 1)

            manager.stepOneTick(world: world)
            #expect(manager.activeEffects.count == 1, "\(effectID) should stay alive after first tick open")
            if let effect = manager.activeEffects.first as? ParticleEffect {
                #expect(effect.frame == 1)
            }
        }
    }

    @Test func dynamicStateParticleEffectsControlAPIs() {
        let world = RecordingWorldContext()
        world.targets[1] = EffectTargetState(objectID: 1, worldPosition: .zero, headHeight: 2.0)
        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )

        let energyOrb = EnergyOrbEffect(request: EffectSpawnRequest(effectID: .ef_chookgi, worldPosition: .zero, ownerObjectID: 1))
        energyOrb.tick(context: context)
        #expect(energyOrb.count == 0)
        energyOrb.setCount(5)
        #expect(energyOrb.count == 5)
        energyOrb.tick(context: context)

        let coins = RichsCoinEffect(request: EffectSpawnRequest(effectID: .ef_rl_b_trap, worldPosition: .zero, ownerObjectID: 1))
        coins.setCoinCount(7)
        coins.tick(context: context)

        let tetra = TetraBallEffect(request: EffectSpawnRequest(effectID: .ef_tetra_vortex_ball_1, worldPosition: .zero, ownerObjectID: 1))
        tetra.tick(context: context)
        #expect(tetra.activeCount == 1)
        tetra.addBall(effectID: .ef_tetra_vortex_ball_2, at: 1)
        #expect(tetra.activeCount == 2)
        tetra.moveFirst(to: 2)
        tetra.removeBall(at: 1)
        #expect(tetra.activeCount == 1)

        let servant = ServantWeaponNewEffect(request: EffectSpawnRequest(effectID: .ef_dk_servantweapon, worldPosition: .zero, ownerObjectID: 1))
        servant.tick(context: context)
        servant.addWeapon()
        servant.addWeapon()
        #expect(servant.weaponCount == 2)
        servant.shoot(.phantom)
        #expect(servant.weaponCount == 1)

        let abyss = FromTheAbyssEffect(request: EffectSpawnRequest(effectID: .ef_unk_2109, worldPosition: .zero, ownerObjectID: 1))
        abyss.tick(context: context)
        abyss.setLevel(3)
        #expect(abyss.level == 3)
        abyss.setLevel(1)
        #expect(abyss.level == 1)

        let talisman = TalismanMarkEffect(request: EffectSpawnRequest(effectID: .ef_unk_2355, worldPosition: .zero, ownerObjectID: 1, level: 4))
        talisman.tick(context: context)
        talisman.playEnd()
        talisman.tick(context: context)

        var collector = EffectPrimitiveBatchCollector(fog: Fog(), modelMatrix: matrix_identity_float4x4)
        energyOrb.collectPrimitiveBatches(into: &collector, fog: Fog(), modelMatrix: matrix_identity_float4x4, world: world)
        coins.collectPrimitiveBatches(into: &collector, fog: Fog(), modelMatrix: matrix_identity_float4x4, world: world)
        #expect(!collector.batches.isEmpty)
    }

    @Test func unregisteredSkillAndFieldEffectsSmokeTest() {
        let world = RecordingWorldContext()
        world.targets[1] = EffectTargetState(objectID: 1, worldPosition: .zero, headHeight: 2.0)
        let context = EffectTickContext(
            world: world,
            assets: nil,
            currentTick: 1,
            usesMinimalEffects: false,
            onSpawnChild: { _ in }
        )
        let request = EffectSpawnRequest(effectID: .ef_none, worldPosition: .zero, ownerObjectID: 1)

        let effects: [ParticleEffect] = [
            BashEffect(request: request),
            MagnumBreakEffect(request: request),
            HitLineEffect(request: request),
            RedLineEffect(request: request),
            GlassWallEffect(request: request),
            HealSpEffect(request: request),
            StealEffect(request: request),
            PokJukEffect(request: request),
            FlowerCastingEffect(request: request),
            SaintCastingEffect(request: request),
            FortuneKissEffect(request: request),
            RichManKimEffect(request: request),
            MapMagicZoneEffect(request: request),
            MappillarEffect(request: request),
            RainbowEffect(request: request),
            StarEffect(request: request),
        ]

        var collector = EffectPrimitiveBatchCollector(fog: Fog(), modelMatrix: matrix_identity_float4x4)
        for effect in effects {
            for _ in 0..<20 {
                effect.tick(context: context)
            }
            effect.collectPrimitiveBatches(into: &collector, fog: Fog(), modelMatrix: matrix_identity_float4x4, world: world)
        }

        #expect(!collector.batches.isEmpty)
        for batch in collector.batches {
            for vertex in batch.vertices {
                #expect(vertex.position.x.isFinite)
                #expect(vertex.position.y.isFinite)
                #expect(vertex.position.z.isFinite)
            }
        }

        let machine = AMachineEffect(request: EffectSpawnRequest(effectID: .ef_a_machine, worldPosition: .zero, ownerObjectID: 1))
        machine.tick(context: context)
        machine.playAttack()
        #expect(machine.state == 1)

        let cane = CaneOfEvilEyeEffect(request: EffectSpawnRequest(effectID: .ef_unk_2307, worldPosition: .zero, ownerObjectID: 1))
        cane.tick(context: context)
        cane.finish()
        cane.tick(context: context)

        let cube = CurseOfCubeEffect(request: EffectSpawnRequest(effectID: .ef_npc_curse_of_red_cube, worldPosition: .zero, ownerObjectID: 1))
        cube.tick(context: context)
        cube.restartWithShock()
        cube.tick(context: context)

        let switcher = EffectResourceSwitcher(request: EffectSpawnRequest(effectID: .ef_unk_2472, worldPosition: .zero, ownerObjectID: 1))
        switcher.setNames(source: "loop.str", target: "end.str")
        switcher.startSwitch()
        #expect(switcher.isSwitching)
        switcher.tick(context: context)
    }

    @Test func mapEffectScriptSpawnsAndConfiguresWorldEffects() async throws {
        let script = await ResourceManager.testing.mapEffectScript(forMapName: "harboro1.rsw")
        #expect(!script.isEmpty)

        let manager = EffectManager()
        let worldEffects: [WorldEffect] = [
            WorldEffect(effectID: EffectID.ef_emitter.rawValue, position: [10, 0, -10]),
            WorldEffect(effectID: EffectID.ef_magic_floor.rawValue, position: [16, 0, -16]),
            WorldEffect(effectID: EffectID.ef_evils_paw.rawValue, position: [18, 0, -18]),
            WorldEffect(effectID: EffectID.ef_wind_effect.rawValue, position: [20, 0, -20]),
            WorldEffect(effectID: EffectID.ef_torch.rawValue, position: [22, 0, -22]),
        ]

        manager.spawnWorldEffects(
            worldEffects,
            mapEffectScript: script,
            mapWidth: 200,
            mapHeight: 180
        )

        #expect(manager.worldEffectMakers.count == 1)
        #expect(manager.worldEffectMakers[0].effectID == .ef_torch)
        #expect(manager.activeEffects.count == 4)

        let emitter = try #require(manager.activeEffects.compactMap { $0 as? EmitterEffect }.first)
        #expect(emitter.count == 30)
        #expect(emitter.texturePath == "smoke2.bmp")
        #expect(emitter.particleSpeed == 9)
        #expect(emitter.sourceBlend == 10)
        #expect(emitter.destinationBlend == 2)

        #expect(manager.activeEffects.contains { $0 is MagicFloorEffect })
        #expect(manager.activeEffects.contains { $0 is EvilsPawEffect })
        #expect(manager.activeEffects.contains { $0 is WindEffect })
    }

    @Test func mapEffectScriptConfiguresMagicFloorEvilsPawAndWindEffects() throws {
        let script = MapEffectScript(
            version: 2,
            magicFloors: [
                MapEffectScript.MagicFloorInfo(
                    index: 0,
                    scaleParameter: 24.0,
                    baseAngle: 45.0,
                    baseAlpha: 180.0,
                    resetsParticles: true
                ),
            ],
            evilsPaws: [
                MapEffectScript.EvilsPawInfo(
                    index: 0,
                    offset: SIMD3<Float>(1, -25, 2),
                    size: 64,
                    frameDelay: 3,
                    resetsParticles: true
                ),
            ],
            windEffects: [
                MapEffectScript.WindEffectInfo(
                    index: 0,
                    ringCount: 3,
                    color: SIMD4<UInt8>(120, 180, 240, 160),
                    particleScale: 15.0,
                    width: 1.5,
                    height: 40.0,
                    angleSpeed: 4.0,
                    arcLength: 180,
                    rotation: SIMD3<Float>(10, 0, 20),
                    sourceBlend: 5,
                    destinationBlend: 7,
                    texturePath: "effect\\cloud11.tga",
                    resetsParticles: true
                ),
            ]
        )

        let manager = EffectManager()
        let world = RecordingWorldContext()
        let worldEffects: [WorldEffect] = [
            WorldEffect(effectID: EffectID.ef_magic_floor.rawValue, position: [10, 0, -10]),
            WorldEffect(effectID: EffectID.ef_evils_paw.rawValue, position: [12, 0, -12]),
            WorldEffect(effectID: EffectID.ef_wind_effect.rawValue, position: [14, 0, -14]),
        ]

        manager.spawnWorldEffects(
            worldEffects,
            mapEffectScript: script,
            mapWidth: 100,
            mapHeight: 100
        )
        #expect(manager.worldEffectMakers.isEmpty)

        let magicFloor = try #require(manager.activeEffects.compactMap { $0 as? MagicFloorEffect }.first)
        #expect(magicFloor.scaleParameter == 24.0)
        #expect(magicFloor.baseAngle == 45.0)
        #expect(magicFloor.baseAlpha == 180.0)

        let evilsPaw = try #require(manager.activeEffects.compactMap { $0 as? EvilsPawEffect }.first)
        #expect(evilsPaw.offset == SIMD3<Float>(1, -25, 2))
        #expect(evilsPaw.size == 64)
        #expect(evilsPaw.frameDelay == 3)

        let wind = try #require(manager.activeEffects.compactMap { $0 as? WindEffect }.first)
        #expect(wind.ringCount == 3)
        #expect(wind.red == 120 && wind.green == 180 && wind.blue == 240 && wind.maxAlpha == 160)
        #expect(wind.particleScale == 15.0)
        #expect(wind.width == 1.5)
        #expect(wind.height == 40.0)

        for _ in 0..<10 {
            manager.stepOneTick(world: world)
        }
        let payloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
        #expect(!payloads.isEmpty)
        #expect(payloads.allSatisfy { !$0.vertices.isEmpty })
    }

    @Test func effectManagerSpawnsArrowProjectileImmediateAndDelayed() throws {
        let manager = EffectManager()
        let world = RecordingWorldContext()
        world.targets[1] = EffectTargetState(objectID: 1, worldPosition: SIMD3<Float>(5, 0, 5), headHeight: 2.0)

        let immediateID = manager.spawnArrowProjectile(
            from: .zero,
            to: SIMD3<Float>(5, 0, 5),
            targetObjectID: 1,
            sourceObjectID: 2,
            sourceJobID: 1500
        )
        #expect(manager.contains(instanceID: immediateID))
        let immediateArrow = try #require(manager.activeEffects.first { $0.id == immediateID } as? ArrowEffect)
        #expect(immediateArrow.sourceJobID == 1500)

        manager.stepOneTick(world: world)
        #expect(immediateArrow.isAlive)

        let delayedID = manager.spawnArrowProjectile(
            from: .zero,
            to: SIMD3<Float>(5, 0, 5),
            targetObjectID: 1,
            sourceObjectID: 2,
            sourceJobID: 4218,
            delay: 0.1
        )
        #expect(manager.contains(instanceID: delayedID))
        #expect(!manager.activeEffects.contains { $0.id == delayedID })

        for _ in 0..<6 {
            manager.stepOneTick(world: world)
        }
        let delayedArrow = try #require(manager.activeEffects.first { $0.id == delayedID } as? ArrowEffect)
        #expect(delayedArrow.sourceJobID == 4218)
    }

    @Test func worldEffectMakerSpawnsEffectsByRangeAndInterval() throws {
        let world = RecordingWorldContext(cameraWorldPosition: SIMD3<Float>(100, 0, 100))
        let manager = EffectManager()
        let torch = WorldEffect(
            effectID: EffectID.ef_torch.rawValue,
            position: SIMD3<Float>(0, 0, 0),
            delay: 30,
            parameters: SIMD4<Float>(1, 2, 3, 4)
        )
        let firefly = WorldEffect(
            effectID: EffectID.ef_firefly.rawValue,
            position: SIMD3<Float>(2, 0, 0),
            delay: 100,
            parameters: .zero
        )

        manager.spawnWorldEffects(
            [torch, firefly],
            mapEffectScript: nil,
            mapWidth: 100,
            mapHeight: 100
        )

        #expect(manager.activeEffects.isEmpty)
        #expect(manager.worldEffectMakers.count == 2)
        #expect(manager.worldEffectMakers[0].spawnInterval == 30)
        #expect((95...105).contains(manager.worldEffectMakers[1].spawnInterval))

        // Out of activation range (130.0 in effect space = 26 world units): nothing spawns.
        for _ in 0..<40 {
            manager.stepOneTick(world: world)
        }
        #expect(manager.activeEffects.isEmpty)

        // Move within range: the overdue torch maker spawns immediately with parameters forwarded.
        world.cameraWorldPosition = SIMD3<Float>(5, 0, 0)
        manager.stepOneTick(world: world)

        let spawnedTorch = try #require(manager.activeEffects.compactMap { $0 as? RagEffect }.first { $0.effectID == .ef_torch })
        #expect(spawnedTorch.param == [1, 2, 3, 4])
    }
}
