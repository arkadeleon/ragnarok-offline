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
import RagnarokWorld
import simd

@MainActor
final class MapSceneRenderResources {
    let device: any MTLDevice
    let textureCache: MetalTextureCache

    private(set) var world: WorldRenderResource?

    private var spriteAssetStore: SpriteAssetStore?
    private(set) var spriteDrawables: [SpriteDrawable] = []

    private var skillUnitModelStore: SkillUnitModelStore?
    private(set) var skillUnitModels: [RSMModelRenderResource] = []

    private(set) var combatTextGlyphSet: CombatTextGlyphSet?
    private(set) var combatTextTexture: (any MTLTexture)?

    private var effectAssetStore: EffectAssetStore?
    private(set) var effectManager = EffectManager()

    init(device: any MTLDevice) {
        self.device = device
        self.textureCache = MetalTextureCache(device: device)
    }

    func loadWorld(_ asset: WorldAsset) {
        world = WorldRenderResource(device: device, asset: asset, textureCache: textureCache)
    }

    func prepareSprites(groundLighting: GroundLighting) {
        spriteAssetStore = SpriteAssetStore(device: device, groundLighting: groundLighting)
        spriteDrawables.removeAll()
    }

    func synchronizeSprites(
        objects: [GameObjectID : MapSceneMapObject],
        items: [GameObjectID : MapSceneDroppedItem]
    ) {
        spriteDrawables = spriteAssetStore?.sync(objects: objects, items: items) ?? []
    }

    func prepareSkillUnitModels(resourceManager: ResourceManager, light: WorldLight) {
        skillUnitModelStore?.removeAll()
        skillUnitModelStore = SkillUnitModelStore(
            device: device,
            resourceManager: resourceManager,
            light: light,
            textureCache: textureCache
        )
        skillUnitModels.removeAll()
    }

    func synchronizeSkillUnitModels(skillUnits: [GameObjectID : MapSceneSkillUnit]) {
        skillUnitModels = skillUnitModelStore?.sync(skillUnits: skillUnits) ?? []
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

    func prepareEffects(resourceManager: ResourceManager) async {
        let assetStore = EffectAssetStore(device: device, resourceManager: resourceManager)
        async let ez2strEffectTable = resourceManager.ez2strEffectTable()
        async let hatEffectTable = resourceManager.hatEffectTable()
        async let forceRenderEffectTable = resourceManager.forceRenderEffectTable()
        async let emotionList = resourceManager.emotionList()
        effectAssetStore = assetStore
        effectManager = await EffectManager(
            assetStore: assetStore,
            ez2strEffectTable: ez2strEffectTable,
            hatEffectTable: hatEffectTable,
            forceRenderEffectTable: forceRenderEffectTable,
            emotionList: emotionList
        )
    }

    func tick(world: any EffectWorldContext) {
        self.world?.tick()
        spriteAssetStore?.tick()
        skillUnitModelStore?.tick()
        effectManager.tick(world: world)
    }

    func collectEffectPayloads(fog: Fog, world: any EffectWorldContext) -> [EffectRenderer.RenderPayload] {
        effectManager.collectPayloads(fog: fog, world: world)
    }

    func loadWorldEffects(
        _ effects: [WorldEffect],
        mapEffectScript: MapEffectScript?,
        mapWidth: Int,
        mapHeight: Int
    ) {
        effectManager.spawnWorldEffects(
            effects,
            mapEffectScript: mapEffectScript,
            mapWidth: mapWidth,
            mapHeight: mapHeight
        )
    }

    func removeAll() {
        spriteAssetStore = nil
        spriteDrawables.removeAll()

        skillUnitModelStore?.removeAll()
        skillUnitModelStore = nil
        skillUnitModels.removeAll()

        combatTextGlyphSet = nil
        combatTextTexture = nil

        effectManager.removeAll()
        effectAssetStore?.removeAll()
        effectAssetStore = nil

        textureCache.removeAll()

        world = nil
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

    func mapSceneDidSpawnEffect(_ request: EffectSpawnRequest) {
        effectManager.spawn(request)
    }

    func mapSceneDidSpawnStatusSprite(
        _ kind: StatusSpriteEffectKind,
        worldPosition: SIMD3<Float>,
        ownerObjectID: GameObjectID?,
        attachmentKey: EffectAttachmentKey
    ) {
        effectManager.spawnStatusSprite(
            kind,
            worldPosition: worldPosition,
            ownerObjectID: ownerObjectID,
            attachmentKey: attachmentKey
        )
    }

    func mapSceneDidSpawnEmotion(emotionID: Int, worldPosition: SIMD3<Float>, ownerObjectID: GameObjectID) {
        effectManager.spawnEmotion(emotionID: emotionID, worldPosition: worldPosition, ownerObjectID: ownerObjectID)
    }

    func mapSceneDidSpawnArrowProjectile(
        from sourceWorldPosition: SIMD3<Float>,
        to targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID?,
        sourceObjectID: GameObjectID?,
        sourceJobID: Int,
        delay: TimeInterval
    ) {
        effectManager.spawnArrowProjectile(
            from: sourceWorldPosition,
            to: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceObjectID: sourceObjectID,
            sourceJobID: sourceJobID,
            delay: delay
        )
    }

    func mapSceneDidSpawnMandraAttack(
        at targetWorldPosition: SIMD3<Float>,
        targetObjectID: GameObjectID?,
        sourceJobID: Int,
        delay: TimeInterval
    ) {
        effectManager.spawnMandraAttack(
            at: targetWorldPosition,
            targetObjectID: targetObjectID,
            sourceJobID: sourceJobID,
            delay: delay
        )
    }

    func mapSceneDidRemoveEffects(ownedBy ownerObjectID: GameObjectID, key: EffectAttachmentKey?) {
        effectManager.removeEffects(ownedBy: ownerObjectID, key: key)
    }

    func mapSceneDidClear() {
        spriteAssetStore?.removeAll()
        spriteDrawables.removeAll()
        skillUnitModels.removeAll()
        effectManager.removeDynamicEffects()
    }
}
