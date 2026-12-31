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

    public nonisolated static var builtInEffectIDs: [EffectID] {
        let particleEffectIDs = ParticleEffectRegistry.supportedEffectIDs
        let ez2strEffectIDs = EZ2STREffectDefinition.definitions.map(\.effectID)
        let ragEffectIDs = RagEffect.supportedEffectIDs
        return Array(Set(particleEffectIDs).union(ez2strEffectIDs).union(ragEffectIDs)).sorted()
    }

    public nonisolated static func hasBuiltInDefinition(for effectID: EffectID) -> Bool {
        ParticleEffectRegistry.supports(effectID)
            || EZ2STREffectDefinition.definition(for: effectID) != nil
            || RagEffect.supports(effectID)
    }

    public let assetStore: EffectAssetStore?
    public var ez2strEffectTable: EZ2STREffectTable?
    public var hatEffectTable: HatEffectTable?
    public var forceRenderEffectTable: ForceRenderEffectTable?
    public var emotionList: EmotionList?
    public var usesEffects: Bool
    public var usesMinimalEffects: Bool

    public private(set) var currentTick: Int = 0
    private(set) var activeEffects: [any EffectInstance] = []
    var worldEffectMakers: [WorldEffectMaker] = []

    private var pendingSpawns: [PendingSpawn] = []

    public init(
        assetStore: EffectAssetStore? = nil,
        ez2strEffectTable: EZ2STREffectTable? = nil,
        hatEffectTable: HatEffectTable? = nil,
        forceRenderEffectTable: ForceRenderEffectTable? = nil,
        emotionList: EmotionList? = nil,
        usesEffects: Bool = true,
        usesMinimalEffects: Bool = false
    ) {
        self.assetStore = assetStore
        self.ez2strEffectTable = ez2strEffectTable
        self.hatEffectTable = hatEffectTable
        self.forceRenderEffectTable = forceRenderEffectTable
        self.emotionList = emotionList
        self.usesEffects = usesEffects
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
    }

    public func tick(world: any EffectWorldContext) {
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

    public func collectPayloads(fog: Fog, world: any EffectWorldContext) -> [EffectRenderer.RenderPayload] {
        let context = EffectRenderContext(
            fog: fog,
            world: world,
            assets: assetStore,
            usesEffects: usesEffects
        )
        var payloads: [EffectRenderer.RenderPayload] = []
        for effect in activeEffects {
            var collector = EffectRenderCollector(fog: fog)
            effect.collect(into: &collector, context: context)
            payloads.append(contentsOf: collector.payloads)
        }
        return payloads
    }

    private func enqueue(_ instances: [any EffectInstance], id: UUID, delay: TimeInterval) {
        if delay > 0 {
            let delayTicks = max(1, Int((delay * FrameTimer.defaultTickRate).rounded()))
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
            } else if let clawMarksEffect = particleEffect as? ChopChopClawMarksEffect,
                      let entry = ez2strEffectTable?.entry(named: "chop_chop") {
                clawMarksEffect.offsetX = entry.offsetX
                clawMarksEffect.offsetY = entry.offsetY
            }
            instances.append(particleEffect)
        } else if let entry = ez2strEffectTable?.entry(for: request.effectID) {
            instances.append(EZ2STREffectEx(id: id, request: request, entry: entry))
        } else if let entry = hatEffectTable?.entry(for: request.effectID) {
            instances.append(EZ2STREffect(id: id, request: request, definition: entry.definition, usesMinimalEffects: usesMinimalEffects))
        } else if let definition = EZ2STREffectDefinition.definition(for: request.effectID) {
            instances.append(EZ2STREffect(id: id, request: request, definition: definition, usesMinimalEffects: usesMinimalEffects))
            if let ragEffect = RagEffect.makeProcedural(id: id, request: request) {
                instances.append(ragEffect)
            }
        } else if let ragEffect = RagEffect.make(id: id, request: request, usesMinimalEffects: usesMinimalEffects) {
            instances.append(ragEffect)
        }

        if forceRenderEffectTable?.isForceRenderEffect(request.effectID.rawValue) == true {
            for instance in instances {
                instance.forceRender = true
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

extension EffectManager {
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

    @discardableResult
    public func spawnEmotion(
        emotionID: Int,
        worldPosition: SIMD3<Float>,
        ownerObjectID: EffectTargetID,
        id: UUID = UUID()
    ) -> UUID? {
        guard let entry = emotionList?.entry(forEmotionID: emotionID) else {
            return nil
        }

        removeEffects(ownedBy: ownerObjectID, key: .emotion)

        let effect = EmotionSpriteEffect(
            id: id,
            actionIndex: entry.actionIndex,
            isChatProhibit: entry.isChatProhibit,
            worldPosition: worldPosition,
            ownerObjectID: ownerObjectID
        )
        enqueue([effect], id: id, delay: 0)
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
            sourceWorldPosition: sourceWorldPosition,
            targetWorldPosition: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceObjectID: sourceObjectID,
            delay: delay
        )
        let effect = ArrowEffect(id: id, request: request)
        effect.sourceJobID = sourceJobID

        enqueue([effect], id: id, delay: delay)
        return id
    }

    public nonisolated static var mandraAttackJobIDs: Set<Int> {
        MandraAttackEffect.supportedJobIDs
    }

    @discardableResult
    public func spawnMandraAttack(
        at targetWorldPosition: SIMD3<Float>,
        targetObjectID: EffectTargetID? = nil,
        sourceJobID: Int = 0,
        startFrame: Float = 0.0,
        delay: TimeInterval = 0,
        id: UUID = UUID()
    ) -> UUID {
        let request = EffectSpawnRequest(
            effectID: .ef_none,
            worldPosition: targetWorldPosition,
            targetWorldPosition: targetWorldPosition,
            targetObjectID: targetObjectID,
            delay: delay
        )
        let effect = MandraAttackEffect(id: id, request: request)
        effect.sourceJobID = sourceJobID
        effect.startFrame = startFrame

        enqueue([effect], id: id, delay: delay)
        return id
    }
}
