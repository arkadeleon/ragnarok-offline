//
//  EffectManagerTests.swift
//  RagnarokEffectsTests
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import Metal
import RagnarokConstants
import RagnarokRendering
import RagnarokResources
import RagnarokScript
import simd
import Testing
@testable import RagnarokEffects

@MainActor
@Suite("EffectManager & EffectAssetStore")
struct EffectManagerTests {
    @Test("60Hz fixed-tick accumulator steps accurately and clamps frame spikes")
    func fixedTickAccumulationAndClamp() {
        let manager = EffectManager()
        let world = RecordingWorldContext()

        #expect(manager.advance(deltaTime: 0.008, world: world) == 0)
        #expect(manager.advance(deltaTime: 0.009, world: world) == 1)
        #expect(manager.advance(deltaTime: 0.05, world: world) == 3)
        #expect(manager.advance(deltaTime: 1.0, world: world) == EffectManager.maxTicksPerUpdate)
        #expect(manager.advance(deltaTime: 0.001, world: world) == 0)
        #expect(manager.currentTick == 8)
    }

    @Test("update(atTime:) anchors first frame and advances monotonically")
    func updateAtTimeAnchoring() {
        let manager = EffectManager()
        let world = RecordingWorldContext()

        #expect(manager.update(atTime: 10.0, world: world) == 0)
        #expect(manager.update(atTime: 10.0 + (2.0 / 60.0), world: world) == 2)
        #expect(manager.update(atTime: 9.5, world: world) == 0)
        #expect(manager.currentTick == 2)
    }

    @Test("Particle effect takes priority over RagEffect and supports query")
    func builtInEffectRoutingPriority() {
        let manager = EffectManager()
        let world = RecordingWorldContext()

        #expect(ParticleEffectRegistry.supports(.ef_heal))
        #expect(RagEffect.supports(.ef_heal))
        #expect(!ParticleEffectRegistry.supports(.ef_fireball))
        #expect(RagEffect.supports(.ef_fireball))

        #expect(manager.supports(.ef_heal))
        #expect(manager.supports(.ef_fireball))
        #expect(!manager.supports(EffectID(rawValue: 999_999)))
        #expect(manager.supportedEffectIDs.contains(.ef_heal))
        #expect(manager.supportedEffectIDs.contains(.ef_fireball))

        #expect(manager.spawn(EffectSpawnRequest(effectID: .ef_heal, worldPosition: .zero, duration: 2.0 / 60.0)) != nil)
        #expect(manager.spawn(EffectSpawnRequest(effectID: .ef_fireball, worldPosition: .zero, duration: 3.0 / 60.0)) != nil)
        #expect(manager.activeEffects.count == 2)
        #expect(manager.activeEffects[0] is HealEffect)
        #expect(manager.activeEffects[1] is RagEffect)

        manager.stepOneTick(world: world)
        manager.stepOneTick(world: world)
        manager.stepOneTick(world: world)
        #expect(!manager.activeEffects.contains { $0.effectID == .ef_fireball })
    }

    @Test("Owner/attachmentKey removal and delayed spawn handle stability")
    func ownerAttachmentRemovalAndDelay() {
        let manager = EffectManager()
        let world = RecordingWorldContext()

        let ownerA: EffectTargetID = 1001
        let ownerB: EffectTargetID = 2002

        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: ownerA, attachmentKey: .cast))
        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: ownerA, attachmentKey: .status(10)))
        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: ownerB, attachmentKey: .cast))
        let delayedID = manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: ownerA, attachmentKey: .status(20), delay: 2.0 / 60.0))

        #expect(delayedID.map(manager.contains(instanceID:)) == true)

        manager.removeEffects(ownedBy: ownerA, key: .cast)
        #expect(manager.activeEffects.count == 2)

        manager.stepOneTick(world: world)
        manager.stepOneTick(world: world)
        #expect(manager.activeEffects.count == 3)
        #expect(delayedID.map(manager.contains(instanceID:)) == true)

        if let delayedID {
            manager.removeEffect(instanceID: delayedID)
            #expect(!manager.contains(instanceID: delayedID))
        }
        #expect(manager.activeEffects.count == 2)

        manager.removeEffects(ownedBy: ownerA)
        #expect(manager.activeEffects.count == 1)
        #expect(manager.activeEffects.first?.ownerObjectID == ownerB)

        manager.spawn(EffectSpawnRequest(effectID: .ef_emitter, worldPosition: .zero, attachmentKey: .world))
        #expect(manager.activeEffects.count == 2)
        manager.removeDynamicEffects()
        #expect(manager.activeEffects.count == 1)
        #expect(manager.activeEffects.first?.attachmentKey == .world)
    }

    @Test("EffectAssetStore shares in-flight load and handles missing preload")
    func assetStoreSTRCacheAndPreload() async {
        guard let device = MTLCreateSystemDefaultDevice() else {
            return
        }

        struct EmptyResourceProvider: ResourceProvider {
            func contentsOfResource(at path: ResourcePath) async throws -> Data {
                throw ResourceError.resourceNotFound(path)
            }
        }

        let resourceManager = ResourceManager(resourceProvider: EmptyResourceProvider())
        let store = EffectAssetStore(device: device, resourceManager: resourceManager)

        #expect(store.strAsset(atPath: "missing.str") == nil)
        #expect(await store.preloadSTRAsset(atPath: "missing.str") == nil)

        store.removeAll()
    }

    @Test("collectPrimitivePayloads keeps batches separate per effect instance for depth sorting")
    func collectPrimitivePayloadsSeparatesEffects() {
        let manager = EffectManager()
        let world = RecordingWorldContext()

        manager.spawn(EffectSpawnRequest(effectID: .ef_kg_kagehumi, worldPosition: [0, 0, 0]))
        manager.spawn(EffectSpawnRequest(effectID: .ef_kg_kagehumi, worldPosition: [20, 0, -10]))
        manager.stepOneTick(world: world)

        let payloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
        #expect(payloads.count == 2)
        #expect(payloads[0].vertices.count == 6)
        #expect(payloads[1].vertices.count == 6)
        #expect(payloads[0].worldCenter.x == 0 && payloads[0].worldCenter.z == 0)
        #expect(payloads[1].worldCenter.x == 20 && payloads[1].worldCenter.z == -10)
    }

    @Test("ForceRenderEffectTable sets forceRender on spawned ParticleEffect and RagEffect")
    func forceRenderEffectTableAppliesForceRender() {
        let forceTable = ForceRenderEffectTable(effectIDs: [
            EffectID.ef_kg_kagehumi.rawValue,
            EffectID.ef_fireball.rawValue,
        ])
        let manager = EffectManager(forceRenderEffectTable: forceTable)
        let world = RecordingWorldContext()
        world.cameraWorldPosition = [1000, 0, 1000]

        manager.spawn(EffectSpawnRequest(effectID: .ef_kg_kagehumi, worldPosition: .zero))
        manager.spawn(EffectSpawnRequest(effectID: .ef_fireball, worldPosition: .zero))

        let particleEffect = manager.activeEffects[0] as? ParticleEffect
        let ragEffect = manager.activeEffects[1] as? RagEffect
        #expect(particleEffect?.forceRender == true)
        #expect(ragEffect?.forceRender == true)

        manager.stepOneTick(world: world)
        #expect(particleEffect?.outsideRange == true)
        #expect(particleEffect?.frame == 1)

        let payloads = manager.collectPrimitivePayloads(fog: Fog(), world: world)
        #expect(!payloads.isEmpty)
    }

    @Test("EffectAttachmentKey isolates bodyState, healthState, and status slots on the same owner")
    func attachmentKeyIsolatesStatusSlots() {
        let manager = EffectManager()
        let owner: EffectTargetID = 42

        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: owner, attachmentKey: .bodyState(1)))
        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: owner, attachmentKey: .healthState(1)))
        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: owner, attachmentKey: .healthState(2)))
        manager.spawn(EffectSpawnRequest(effectID: .ef_blessing, worldPosition: .zero, ownerObjectID: owner, attachmentKey: .status(1)))

        manager.removeEffects(ownedBy: owner, key: .healthState(1))
        #expect(manager.activeEffects.count == 3)
        #expect(manager.activeEffects.contains { $0.attachmentKey == .bodyState(1) })
        #expect(manager.activeEffects.contains { $0.attachmentKey == .healthState(2) })
        #expect(manager.activeEffects.contains { $0.attachmentKey == .status(1) })

        manager.removeEffects(ownedBy: owner, key: .bodyState(1))
        #expect(manager.activeEffects.count == 2)
        #expect(manager.activeEffects.contains { $0.attachmentKey == .healthState(2) })
        #expect(manager.activeEffects.contains { $0.attachmentKey == .status(1) })
    }

    @Test("StatusSpriteEffect follows owner, updates curse direction, and retires on owner disappearance")
    func statusSpriteEffectLifecycleAndDirection() {
        let manager = EffectManager()
        let world = RecordingWorldContext()
        let owner: EffectTargetID = 77
        world.targets[owner] = EffectTargetState(
            objectID: owner,
            worldPosition: [2, 0, -4],
            facingAngle: 90
        )
        world.cameraYawDegrees = 0

        let stunID = manager.spawnStatusSprite(
            .stun,
            worldPosition: .zero,
            ownerObjectID: owner,
            attachmentKey: .bodyState(3)
        )
        let curseID = manager.spawnStatusSprite(
            .curse,
            worldPosition: .zero,
            ownerObjectID: owner,
            attachmentKey: .healthState(16)
        )
        let smokeID = manager.spawnStatusSprite(
            .smoke,
            worldPosition: [1, 0, 1],
            ownerObjectID: owner
        )

        manager.stepOneTick(world: world)

        let stun = manager.activeEffects.first { $0.id == stunID } as? StatusSpriteEffect
        let curse = manager.activeEffects.first { $0.id == curseID } as? StatusSpriteEffect
        let smoke = manager.activeEffects.first { $0.id == smokeID } as? StatusSpriteEffect

        #expect(stun != nil)
        #expect(stun?.particle.position == [10, -20, 20])

        #expect(curse != nil)
        #expect(curse?.particle.position == [10, -15, 20])
        #expect(curse?.particle.alpha == 127)
        #expect(curse?.particle.animation == 6)
        #expect(curse?.particle.depthOffset == -0.001)

        // One-shot smoke stays anchored at its spawn position instead of following the owner.
        #expect(smoke != nil)
        #expect(smoke?.particle.position == [5, 0, -5])

        world.targets[owner] = EffectTargetState(
            objectID: owner,
            worldPosition: [4, 0, -6],
            facingAngle: 225
        )
        manager.stepOneTick(world: world)
        #expect(curse?.particle.animation == 3)
        #expect(curse?.particle.depthOffset == 0.001)

        // Removing the owner retires following status sprites while leaving anchored smoke alive.
        world.targets.removeValue(forKey: owner)
        manager.stepOneTick(world: world)
        #expect(!manager.contains(instanceID: stunID))
        #expect(!manager.contains(instanceID: curseID))
        #expect(manager.contains(instanceID: smokeID))
    }

    @Test func keepAliveRagEffectExtendsDurationAndAppliesColorChannels() {
        let manager = EffectManager()
        let world = RecordingWorldContext()
        let unitID: EffectTargetID = 500_001
        world.targets[unitID] = EffectTargetState(objectID: unitID, worldPosition: [3, 0, -4])

        let request = EffectSpawnRequest(
            effectID: .ef_demonicfire,
            worldPosition: [3, 0, -4],
            ownerObjectID: unitID,
            attachmentKey: .skillUnit(unitID),
            duration: 10.0 / 60.0,
            keepsAlive: true,
            colorChannels: [20, 20, 180]
        )

        let id = manager.spawn(request)
        #expect(id != nil)

        for _ in 0..<40 {
            manager.stepOneTick(world: world)
        }

        let effect = manager.activeEffects.first { $0.id == id } as? RagEffect
        #expect(effect != nil)
        #expect(effect?.isMasterAlive == true)
        #expect(effect?.colorChannels[0] == 20)
        #expect(effect?.colorChannels[1] == 20)
        #expect(effect?.colorChannels[2] == 180)
        #expect((effect?.duration ?? 0) > (effect?.stateCnt ?? 0))

        manager.removeEffects(ownedBy: unitID, key: .skillUnit(unitID))
        #expect(id.map { !manager.contains(instanceID: $0) } == true)
    }

    @Test func screenEffectOverridesTransformAndFollowCamera() {
        let manager = EffectManager()
        let world = RecordingWorldContext()
        world.cameraYawDegrees = 0

        let request = EffectSpawnRequest(
            effectID: .ef_stratum_tremor,
            worldPosition: .zero,
            strTransform: STREffectTransform(angle: 90),
            followCamera: true
        )

        let id = manager.spawn(request)
        let screenEffect = manager.activeEffects.first { $0.id == id } as? EZ2STRScreenEffect
        #expect(screenEffect != nil)
        #expect(screenEffect?.followCamera == true)
        #expect(screenEffect?.particle.transform.angle == 90)

        manager.stepOneTick(world: world)
        world.cameraYawDegrees = 30
        manager.stepOneTick(world: world)
        #expect(screenEffect?.particle.transform.angle == 60)
    }

    @Test func removeEffectsTransitionsCaneOfEvilEyeToEndPhase() {
        let manager = EffectManager()
        let world = RecordingWorldContext()
        let unitID: EffectTargetID = 500_002
        world.targets[unitID] = EffectTargetState(objectID: unitID, worldPosition: .zero)

        let request = EffectSpawnRequest(
            effectID: .ef_cane_of_evil_eye,
            worldPosition: .zero,
            ownerObjectID: unitID,
            attachmentKey: .skillUnit(unitID)
        )

        let id = manager.spawn(request)
        manager.stepOneTick(world: world)
        #expect(id.map { manager.contains(instanceID: $0) } == true)

        manager.removeEffects(ownedBy: unitID, key: .skillUnit(unitID))
        world.targets.removeValue(forKey: unitID)
        manager.stepOneTick(world: world)
        #expect(id.map { manager.contains(instanceID: $0) } == true)

        manager.removeDynamicEffects()
        #expect(id.map { !manager.contains(instanceID: $0) } == true)
    }
}
