//
//  MapSceneRenderResources.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/24.
//

import Foundation
import Metal
import RagnarokEffects
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import RagnarokScript
import simd

@MainActor
final class MapSceneRenderResources {
    let device: any MTLDevice

    private(set) var world: WorldRenderResource?

    private var spriteAssetStore: SpriteAssetStore?
    private(set) var spriteDrawables: [SpriteDrawable] = []

    private(set) var combatTextGlyphSet: CombatTextGlyphSet?
    private(set) var combatTextTexture: (any MTLTexture)?

    private var effectAssetLoader: EffectAssetLoader?
    private var effectAssetStore: EffectAssetStore?
    private(set) var effectManager = EffectManager()
    private(set) var worldEffectResources: [EffectRenderResourceGroup] = []
    private var effectResources: [UUID : EffectRenderResourceGroup] = [:]
    private var managedEffectIDs: Set<UUID> = []
    private var effectLoadTasks: [UUID : Task<Void, Never>] = [:]
    private var onEffectSound: (@MainActor (_ name: String, _ delay: TimeInterval) -> Void)?

    let textTextureCache: TextTextureCache

    init(device: any MTLDevice) {
        self.device = device
        self.textTextureCache = TextTextureCache(device: device)
    }

    func loadWorld(_ asset: WorldAsset) {
        world = WorldRenderResource(device: device, asset: asset)
    }

    func prepareSprites(shadowmap: GroundShadowmap) {
        spriteAssetStore = SpriteAssetStore(device: device, shadowmap: shadowmap)
        spriteDrawables.removeAll()
    }

    func synchronizeSprites(
        objects: [GameObjectID : MapSceneMapObject],
        items: [GameObjectID : MapSceneDroppedItem],
        deltaTime: TimeInterval = 0
    ) {
        spriteDrawables = spriteAssetStore?.sync(objects: objects, items: items, deltaTime: deltaTime) ?? []
    }

    func prepareCombatTexts(resourceManager: ResourceManager) async {
        combatTextGlyphSet = nil
        combatTextTexture = nil

        do {
            let glyphSet = try await CombatTextGlyphSet(resourceManager: resourceManager)
            combatTextGlyphSet = glyphSet
            combatTextTexture = MetalTextureFactory.makeTexture(
                from: glyphSet.atlasImage,
                device: device,
                label: "combat-text-atlas"
            )
        } catch {
            logger.warning("Map scene failed to load combat text glyphs: \(error)")
        }
    }

    func prepareEffects(
        resourceManager: ResourceManager,
        onSound: @escaping @MainActor (_ name: String, _ delay: TimeInterval) -> Void
    ) async {
        cancelEffectLoads()
        effectAssetLoader = EffectAssetLoader(resourceManager: resourceManager)
        let assetStore = EffectAssetStore(device: device, resourceManager: resourceManager)
        async let ez2strEffectTable = resourceManager.ez2strEffectTable()
        async let hatEffectTable = resourceManager.hatEffectTable()
        effectAssetStore = assetStore
        effectManager = await EffectManager(
            assetStore: assetStore,
            ez2strEffectTable: ez2strEffectTable,
            hatEffectTable: hatEffectTable
        )
        worldEffectResources.removeAll()
        effectResources.removeAll()
        managedEffectIDs.removeAll()
        onEffectSound = onSound
    }

    func updateEffects(atTime currentTime: TimeInterval, world: any EffectWorldContext) {
        effectManager.update(atTime: currentTime, world: world)
    }

    func collectSTRPayloads(fog: Fog, world: any EffectWorldContext) -> [STREffectRenderer.RenderPayload] {
        effectManager.collectSTRPayloads(fog: fog, world: world)
    }

    func collectPrimitivePayloads(fog: Fog, world: any EffectWorldContext) -> [EffectPrimitiveBatchRenderer.RenderPayload] {
        effectManager.collectPrimitivePayloads(fog: fog, world: world)
    }

    func loadWorldEffects(
        _ effects: [WorldEffect],
        mapEffectScript: MapEffectScript?,
        mapWidth: Int,
        mapHeight: Int
    ) async {
        let remainingEffects = effectManager.spawnWorldEffects(
            effects,
            mapEffectScript: mapEffectScript,
            mapWidth: mapWidth,
            mapHeight: mapHeight
        )

        guard let effectAssetLoader else {
            return
        }

        var resources: [EffectRenderResourceGroup] = []
        for effect in remainingEffects {
            let effectID = EffectID(rawValue: effect.effectID)
            let definitions = EffectTable.definitions(for: effectID)
            do {
                let assetGroup = try await effectAssetLoader.loadAssetGroup(with: definitions)
                resources.append(
                    EffectRenderResourceGroup(
                        device: device,
                        assetGroup: assetGroup,
                        creationTime: 0,
                        worldPosition: effect.position
                    )
                )
            } catch {
                logger.warning("World failed to load effect \(effectID.rawValue): \(error)")
            }
        }

        worldEffectResources = resources
    }

    private func loadEffect(_ effect: MapSceneEffect, reference: EffectReference) {
        let instanceID = effect.id
        effectLoadTasks.removeValue(forKey: instanceID)?.cancel()
        effectResources.removeValue(forKey: instanceID)

        effectLoadTasks[instanceID] = Task { [weak self] in
            guard let self else {
                return
            }
            defer {
                self.effectLoadTasks[instanceID] = nil
            }

            do {
                guard let effectAssetLoader else {
                    return
                }

                let definitions = EffectTable.definitions(for: reference)
                let assetGroup = try await effectAssetLoader.loadAssetGroup(with: definitions)
                guard !Task.isCancelled else {
                    return
                }

                guard effectLoadTasks[instanceID] != nil else {
                    return
                }

                let resourceGroup = EffectRenderResourceGroup(
                    device: device,
                    assetGroup: assetGroup,
                    creationTime: effect.creationTime,
                    delay: effect.delay,
                    duration: effect.duration,
                    worldPosition: effect.worldPosition,
                    sourceWorldPosition: effect.sourceWorldPosition
                )

                for sound in resourceGroup.sounds {
                    onEffectSound?(sound.name, effect.delay + sound.delay)
                }

                effectResources[instanceID] = resourceGroup
            } catch {
                logger.warning("Map scene failed to load effect \(reference): \(error)")
            }
        }
    }

    func effectResource(for instanceID: UUID) -> EffectRenderResourceGroup? {
        effectResources[instanceID]
    }

    func expiredEffectInstanceIDs(atTime time: TimeInterval) -> [UUID] {
        var expiredIDs = effectResources.compactMap { instanceID, resourceGroup in
            resourceGroup.isExpired(atTime: time) ? instanceID : nil
        }
        for instanceID in managedEffectIDs where !effectManager.contains(instanceID: instanceID) {
            expiredIDs.append(instanceID)
        }
        return expiredIDs
    }

    private func removeEffect(instanceID: UUID) {
        managedEffectIDs.remove(instanceID)
        effectManager.removeEffect(instanceID: instanceID)
        effectResources.removeValue(forKey: instanceID)
        effectLoadTasks.removeValue(forKey: instanceID)?.cancel()
    }

    func removeAll() {
        spriteAssetStore = nil
        spriteDrawables.removeAll()

        combatTextGlyphSet = nil
        combatTextTexture = nil

        cancelEffectLoads()
        effectManager.removeAll()
        effectAssetStore?.removeAll()
        effectAssetStore = nil
        effectAssetLoader = nil
        worldEffectResources.removeAll()
        effectResources.removeAll()
        managedEffectIDs.removeAll()
        onEffectSound = nil

        textTextureCache.removeAll()

        world = nil
    }

    private func cancelEffectLoads() {
        for task in effectLoadTasks.values {
            task.cancel()
        }
        effectLoadTasks.removeAll()
    }
}

extension MapSceneRenderResources: MapSceneObserver {
    func mapSceneDidAddObject(_ object: MapSceneMapObject) {
    }

    func mapSceneDidUpdateObjectSprite(_ object: MapSceneMapObject) {
    }

    func mapSceneDidRemoveObject(objectID: GameObjectID) {
        spriteAssetStore?.removeObjectTextures(forObjectID: objectID)
    }

    func mapSceneDidAddItem(_ item: MapSceneDroppedItem) {
    }

    func mapSceneDidRemoveItem(objectID: GameObjectID) {
        spriteAssetStore?.removeItemTextures(forItemID: objectID)
    }

    func mapSceneDidAddEffect(_ effect: MapSceneEffect) {
        switch effect.kind {
        case .effect(let reference):
            if case .id(let effectID) = reference, effectManager.supports(effectID) {
                let request = EffectSpawnRequest(
                    effectID: effectID,
                    worldPosition: effect.worldPosition,
                    sourceWorldPosition: effect.sourceWorldPosition,
                    ownerObjectID: effect.ownerObjectID,
                    targetObjectID: effect.targetObjectID,
                    sourceObjectID: effect.sourceObjectID,
                    attachmentKey: effect.attachmentKey,
                    level: effect.level,
                    delay: effect.delay,
                    duration: effect.duration,
                    strTransform: effect.strTransform,
                    strRenderMode: effect.strRenderMode
                )
                if effectManager.spawn(request, id: effect.id) != nil {
                    managedEffectIDs.insert(effect.id)
                    return
                }
            }

            loadEffect(effect, reference: reference)
        case .arrowProjectile(let sourceJobID):
            effectManager.spawnArrowProjectile(
                from: effect.sourceWorldPosition ?? effect.worldPosition,
                to: effect.worldPosition,
                targetObjectID: effect.targetObjectID,
                sourceObjectID: effect.sourceObjectID,
                sourceJobID: sourceJobID,
                delay: effect.delay,
                id: effect.id
            )
            managedEffectIDs.insert(effect.id)
        }
    }

    func mapSceneDidRemoveEffect(instanceID: UUID) {
        removeEffect(instanceID: instanceID)
    }

    func mapSceneDidClear() {
        spriteAssetStore?.removeAll()
        spriteDrawables.removeAll()
        cancelEffectLoads()
        for instanceID in managedEffectIDs {
            effectManager.removeEffect(instanceID: instanceID)
        }
        effectResources.removeAll()
        managedEffectIDs.removeAll()
    }
}
