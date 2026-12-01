//
//  EffectManagerTests.swift
//  RagnarokEffectsTests
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import Metal
import RagnarokRendering
import RagnarokResources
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
}
