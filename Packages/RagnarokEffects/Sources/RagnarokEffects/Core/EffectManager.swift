//
//  EffectManager.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import RagnarokConstants
import RagnarokRendering
import RagnarokResources
import RagnarokScript
import simd

@MainActor
public final class EffectManager {
    private struct PendingSpawn {
        let id: UUID
        let instances: [any EffectInstance]
        var remainingTicks: Int
    }

    public nonisolated static let tickRate: Double = 60.0
    public nonisolated static let tickDuration: TimeInterval = 1.0 / tickRate
    public nonisolated static let maxTicksPerUpdate: Int = 4

    public nonisolated static var builtInEffectIDs: [EffectID] {
        let particleEffectIDs = ParticleEffectRegistry.supportedEffectIDs
        let screenEffectIDs = EZ2STRScreenEffectDefinition.definitions.map(\.effectID)
        let ragEffectIDs = RagEffect.supportedEffectIDs
        return Array(Set(particleEffectIDs).union(screenEffectIDs).union(ragEffectIDs)).sorted()
    }

    public nonisolated static func hasBuiltInDefinition(for effectID: EffectID) -> Bool {
        ParticleEffectRegistry.supports(effectID)
            || EZ2STRScreenEffectDefinition.definition(for: effectID) != nil
            || RagEffect.supports(effectID)
    }

    public let assetStore: EffectAssetStore?
    public var ez2strEffectTable: EZ2STREffectTable?
    public var hatEffectTable: HatEffectTable?
    public var forceRenderEffectTable: ForceRenderEffectTable?
    public var usesMinimalEffects: Bool

    public private(set) var currentTick: Int = 0
    private(set) var activeEffects: [any EffectInstance] = []
    var worldEffectMakers: [WorldEffectMaker] = []

    private var pendingSpawns: [PendingSpawn] = []

    private var lastUpdateTime: TimeInterval?
    private var tickAccumulator: TimeInterval = 0

    public init(
        assetStore: EffectAssetStore? = nil,
        ez2strEffectTable: EZ2STREffectTable? = nil,
        hatEffectTable: HatEffectTable? = nil,
        forceRenderEffectTable: ForceRenderEffectTable? = nil,
        usesMinimalEffects: Bool = false
    ) {
        self.assetStore = assetStore
        self.ez2strEffectTable = ez2strEffectTable
        self.hatEffectTable = hatEffectTable
        self.forceRenderEffectTable = forceRenderEffectTable
        self.usesMinimalEffects = usesMinimalEffects
    }

    public func supports(_ effectID: EffectID) -> Bool {
        Self.hasBuiltInDefinition(for: effectID)
            || ez2strEffectTable?.entry(for: effectID) != nil
            || hatEffectTable?.entry(for: effectID) != nil
    }

    public var supportedEffectIDs: [EffectID] {
        Set(Self.builtInEffectIDs)
            .union(ez2strEffectTable?.effectIDs ?? [])
            .union(hatEffectTable?.effectIDs ?? [])
            .sorted()
    }

    public var hasEffects: Bool {
        !activeEffects.isEmpty || !pendingSpawns.isEmpty
    }

    public var effectCount: Int {
        activeEffects.count + pendingSpawns.count
    }

    public func contains(instanceID: UUID) -> Bool {
        activeEffects.contains { $0.id == instanceID }
            || pendingSpawns.contains { $0.id == instanceID }
    }

    @discardableResult
    public func spawn(_ request: EffectSpawnRequest, id: UUID = UUID()) -> UUID? {
        let instances = makeInstances(id: id, request: request)
        guard !instances.isEmpty else {
            return nil
        }

        enqueue(instances, id: id, delay: request.delay)
        return id
    }

    @discardableResult
    public func spawnArrowProjectile(
        from sourceWorldPosition: SIMD3<Float>,
        to targetWorldPosition: SIMD3<Float>,
        targetObjectID: EffectTargetID? = nil,
        sourceObjectID: EffectTargetID? = nil,
        sourceJobID: Int = 0,
        delay: TimeInterval = 0,
        id: UUID = UUID()
    ) -> UUID {
        let request = EffectSpawnRequest(
            effectID: .ef_none,
            worldPosition: sourceWorldPosition,
            sourceWorldPosition: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceObjectID: sourceObjectID,
            delay: delay
        )
        let effect = ArrowEffect(id: id, request: request)
        effect.sourceJobID = sourceJobID

        enqueue([effect], id: id, delay: delay)
        return id
    }

    @discardableResult
    public func spawnStatusSprite(
        _ kind: StatusSpriteEffectKind,
        worldPosition: SIMD3<Float>,
        ownerObjectID: EffectTargetID? = nil,
        attachmentKey: EffectAttachmentKey = .untagged,
        delay: TimeInterval = 0,
        id: UUID = UUID()
    ) -> UUID {
        let effect = StatusSpriteEffect(
            id: id,
            kind: kind,
            worldPosition: worldPosition,
            ownerObjectID: ownerObjectID,
            attachmentKey: attachmentKey
        )
        enqueue([effect], id: id, delay: delay)
        return id
    }

    public func removeEffects(ownedBy ownerObjectID: EffectTargetID, key: EffectAttachmentKey? = nil) {
        pendingSpawns.removeAll { spawn in
            spawn.instances.contains {
                $0.ownerObjectID == ownerObjectID && (key == nil || $0.attachmentKey == key)
            }
        }
        activeEffects.removeAll { effect in
            let matches = effect.ownerObjectID == ownerObjectID && (key == nil || effect.attachmentKey == key)
            guard matches else {
                return false
            }
            if let caneOfEvilEyeEffect = effect as? CaneOfEvilEyeEffect {
                caneOfEvilEyeEffect.finish()
                return false
            }
            effect.stop()
            return true
        }
    }

    public func removeEffect(instanceID: UUID) {
        pendingSpawns.removeAll {
            $0.id == instanceID
        }
        activeEffects.removeAll {
            guard $0.id == instanceID else {
                return false
            }
            $0.stop()
            return true
        }
    }

    public func removeDynamicEffects() {
        pendingSpawns.removeAll()
        activeEffects.removeAll { effect in
            guard effect.attachmentKey != .world else {
                return false
            }
            effect.stop()
            return true
        }
    }

    public func removeAll() {
        pendingSpawns.removeAll()
        worldEffectMakers.removeAll()
        activeEffects.forEach {
            $0.stop()
        }
        activeEffects.removeAll()
        lastUpdateTime = nil
        tickAccumulator = 0
    }

    @discardableResult
    public func update(atTime time: TimeInterval, world: any EffectWorldContext) -> Int {
        guard let previousTime = lastUpdateTime else {
            lastUpdateTime = time
            return 0
        }
        lastUpdateTime = time
        return advance(deltaTime: max(0, time - previousTime), world: world)
    }

    @discardableResult
    public func advance(deltaTime: TimeInterval, world: any EffectWorldContext) -> Int {
        guard deltaTime > 0 else {
            return 0
        }

        let epsilon: TimeInterval = 1e-9
        tickAccumulator += deltaTime

        var ticks = 0
        while tickAccumulator + epsilon >= Self.tickDuration && ticks < Self.maxTicksPerUpdate {
            tickAccumulator = max(0, tickAccumulator - Self.tickDuration)
            stepOneTick(world: world)
            ticks += 1
        }

        if ticks == Self.maxTicksPerUpdate && tickAccumulator + epsilon >= Self.tickDuration {
            tickAccumulator = tickAccumulator.truncatingRemainder(dividingBy: Self.tickDuration)
        }

        return ticks
    }

    public func stepOneTick(world: any EffectWorldContext) {
        currentTick += 1
        processPendingSpawns()
        processWorldEffectMakers(world: world)

        var childRequests: [EffectSpawnRequest] = []
        let context = EffectTickContext(
            world: world,
            assets: assetStore,
            currentTick: currentTick,
            usesMinimalEffects: usesMinimalEffects,
            onSpawnChild: {
                childRequests.append($0)
            }
        )

        for effect in activeEffects where effect.isAlive {
            effect.tick(context: context)
        }

        activeEffects.removeAll {
            !$0.isAlive
        }

        for childRequest in childRequests where spawn(childRequest) == nil {
            world.spawnChildEffect(childRequest)
        }
    }

    public func collectSTRPayloads(
        fog: Fog,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        world: any EffectWorldContext
    ) -> [STREffectRenderer.RenderPayload] {
        var payloads: [STREffectRenderer.RenderPayload] = []
        for effect in activeEffects {
            if let renderable = effect as? any STREffectRenderable {
                let strPayloads = renderable.makeSTRRenderPayloads(fog: fog, modelMatrix: modelMatrix, world: world)
                payloads.append(contentsOf: strPayloads)
            }
        }
        return payloads
    }

    public func collectPrimitivePayloads(
        fog: Fog,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        world: any EffectWorldContext
    ) -> [EffectPrimitiveBatchRenderer.RenderPayload] {
        var payloads: [EffectPrimitiveBatchRenderer.RenderPayload] = []
        for effect in activeEffects {
            if let renderable = effect as? any EffectPrimitiveRenderable {
                var collector = EffectPrimitiveBatchCollector(fog: fog, modelMatrix: modelMatrix)
                renderable.collectPrimitiveBatches(into: &collector, fog: fog, modelMatrix: modelMatrix, world: world)
                payloads.append(contentsOf: collector.batches)
            }
        }
        return payloads
    }

    private func enqueue(_ instances: [any EffectInstance], id: UUID, delay: TimeInterval) {
        if delay > 0 {
            let delayTicks = max(1, Int((delay * Self.tickRate).rounded()))
            let spawn = PendingSpawn(id: id, instances: instances, remainingTicks: delayTicks)
            pendingSpawns.append(spawn)
        } else {
            activeEffects.append(contentsOf: instances)
        }
    }

    private func makeInstances(id: UUID, request: EffectSpawnRequest) -> [any EffectInstance] {
        var instances: [any EffectInstance] = []
        if let particleEffect = ParticleEffectRegistry.make(id: id, request: request) {
            if let footprintEffect = particleEffect as? FootprintEffect,
               let info = hatEffectTable?.footprintPNGInfo(forHatEffectID: request.level) {
                footprintEffect.leftTexturePath = info.leftFile
                footprintEffect.rightTexturePath = info.rightFile
                footprintEffect.scaleParameter = Float(info.scale)
                footprintEffect.baseAlpha = Double(info.alpha)
                footprintEffect.effectLifetime = info.duration
                footprintEffect.stepDistance = info.stride
            } else if let footprintSTREffect = particleEffect as? FootprintSTREffect,
                      let info = hatEffectTable?.footprintSTRInfo(forHatEffectID: request.level) {
                footprintSTREffect.bottomFiles = (info.bottomLeftFile, info.bottomRightFile)
                footprintSTREffect.topFiles = (info.topLeftFile, info.topRightFile)
                footprintSTREffect.bottomScale = info.bottomScale
                footprintSTREffect.topScale = info.topScale
                footprintSTREffect.topHeight = info.topHeight
                footprintSTREffect.stepDistance = info.stride
                footprintSTREffect.footGap = info.gap
                footprintSTREffect.adjustAngle = info.adjustsAngle
            }
            instances.append(particleEffect)
        } else if let entry = ez2strEffectTable?.entry(for: request.effectID) {
            instances.append(EZ2STREffect(id: id, request: request, entry: entry))
        } else if let entry = hatEffectTable?.entry(for: request.effectID) {
            instances.append(EZ2STRScreenEffect(id: id, request: request, definition: entry.definition))
        } else if let definition = EZ2STRScreenEffectDefinition.definition(for: request.effectID) {
            instances.append(EZ2STRScreenEffect(id: id, request: request, definition: definition))
            if let ragEffect = RagEffect.makeProcedural(id: id, request: request) {
                instances.append(ragEffect)
            }
        } else if let ragEffect = RagEffect.make(id: id, request: request, usesMinimalEffects: usesMinimalEffects) {
            instances.append(ragEffect)
        }

        if forceRenderEffectTable?.isForceRenderEffect(request.effectID.rawValue) == true {
            for instance in instances {
                if let particleEffect = instance as? ParticleEffect {
                    particleEffect.forceRender = true
                } else if let ragEffect = instance as? RagEffect {
                    ragEffect.forceRender = true
                }
            }
        }

        return instances
    }

    private func processPendingSpawns() {
        guard !pendingSpawns.isEmpty else {
            return
        }

        var readySpawns: [PendingSpawn] = []
        pendingSpawns = pendingSpawns.compactMap { pendingSpawn in
            var nextSpawn = pendingSpawn
            nextSpawn.remainingTicks -= 1
            if nextSpawn.remainingTicks <= 0 {
                readySpawns.append(nextSpawn)
                return nil
            }
            return nextSpawn
        }

        for spawn in readySpawns {
            activeEffects.append(contentsOf: spawn.instances)
        }
    }
}
