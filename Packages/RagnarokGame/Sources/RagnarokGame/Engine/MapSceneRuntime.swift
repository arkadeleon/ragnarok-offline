//
//  MapSceneRuntime.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/24.
//

import Foundation
import Metal
import RagnarokCore
import RagnarokEffects
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import RagnarokWorld
import simd

@MainActor
final class MapSceneRuntime {
    private static let cameraTargetOffset = SIMD3<Float>(0, 0.5, 0)
    private static let cameraFieldOfViewDegrees: Float = 15

    let scene: MapScene
    let world: WorldResource
    let renderResources: MapSceneRenderResources
    let overlayState = MapObjectOverlayState()
    var lastCamera: RenderCamera?
    private var frameTimer: FrameTimer = .default

    init(
        scene: MapScene,
        world: WorldResource,
        renderResources: MapSceneRenderResources
    ) {
        self.scene = scene
        self.world = world
        self.renderResources = renderResources

        scene.observer = renderResources
    }

    func load(progress: Progress) async throws {
        let worldAssetLoader = WorldAssetLoader()
        let worldAsset = try await worldAssetLoader.load(
            world: world,
            resourceManager: scene.resourceManager,
            progress: progress
        )

        let mapEffectScript = await scene.resourceManager.mapEffectScript(forMapName: scene.mapName)

        renderResources.loadWorld(worldAsset)

        renderResources.prepareSprites(groundLighting: GroundLighting(gat: world.gat, gnd: world.gnd))
        renderResources.prepareSkillUnitModels(resourceManager: scene.resourceManager, light: worldAsset.light)
        await renderResources.prepareCombatTexts(resourceManager: scene.resourceManager)
        await renderResources.prepareEffects(resourceManager: scene.resourceManager)
        renderResources.loadWorldEffects(
            worldAsset.effects,
            mapEffectScript: mapEffectScript,
            mapWidth: Int(world.gnd.width),
            mapHeight: Int(world.gnd.height)
        )

        await scene.load(world: world)
    }

    func unload() {
        scene.unload()
        renderResources.removeAll()
        overlayState.removeAll()
        lastCamera = nil
        frameTimer.reset()
    }

    func update(atTime currentTime: TimeInterval) {
        let ticks = frameTimer.advance(atTime: currentTime, maxDeltaTime: 0.1)
        for _ in 0..<ticks {
            scene.tick()
            renderResources.tick(world: scene)
        }

        renderResources.synchronizeSprites(objects: scene.world.objects, items: scene.world.items)
        renderResources.synchronizeSkillUnitModels(skillUnits: scene.world.skillUnits)
    }

    /// Builds the render camera from the scene camera's settings and smoothed focus.
    ///
    /// iOS and macOS draw the map from this camera. visionOS draws it from the eye instead,
    /// and uses this camera's view matrix to place the map around the viewer.
    func makeCamera(viewport: MTLViewport) -> RenderCamera {
        let camera = scene.camera
        let targetPosition = camera.target ?? scene.world.player.worldPosition
        let worldTarget = targetPosition + Self.cameraTargetOffset + camera.shakeOffset

        let viewportHeight = max(Float(viewport.height), 1)
        let aspectRatio = max(Float(viewport.width) / viewportHeight, .leastNonzeroMagnitude)
        #if os(visionOS)
        let nearZ: Float = 0.1
        #else
        let nearZ: Float = max(0.5, min(2.0, camera.distance * 0.1))
        #endif
        let farZ = max(camera.distance * 4, 1000)

        let cameraOrientation =
            simd_quatf(angle: -camera.azimuth, axis: [0, 1, 0]) *
            simd_quatf(angle: -camera.elevation, axis: [1, 0, 0])
        var cameraPosition = worldTarget + cameraOrientation.act([0, 0, camera.distance])
        let cameraUp = cameraOrientation.act([0, 1, 0])

        let forward = simd_normalize(worldTarget - cameraPosition)
        let nearPlanePosition = cameraPosition + forward * nearZ
        let terrainHeight = max(
            scene.world.mapGrid.height(atWorldX: cameraPosition.x, worldZ: cameraPosition.z),
            scene.world.mapGrid.height(atWorldX: nearPlanePosition.x, worldZ: nearPlanePosition.z)
        )
        let minimumCameraY = terrainHeight + max(0.5, nearZ * 1.25)
        if cameraPosition.y < minimumCameraY {
            cameraPosition.y = minimumCameraY
        }
        scene.lastCameraWorldPosition = cameraPosition

        let offset = cameraPosition - worldTarget
        let horizontalDistance = simd_length(SIMD2<Float>(offset.x, offset.z))
        let effectiveElevation = horizontalDistance > .leastNonzeroMagnitude
            ? atan2(offset.y, horizontalDistance)
            : camera.elevation

        return RenderCamera(
            viewMatrix: lookAt(cameraPosition, worldTarget, cameraUp),
            projectionMatrix: perspective(radians(Self.cameraFieldOfViewDegrees), aspectRatio, nearZ, farZ),
            position: cameraPosition,
            azimuth: camera.azimuth,
            elevation: effectiveElevation
        )
    }

    func makeRenderQueue() -> RenderQueue<MapSceneRenderer.RenderPayload> {
        let queue = RenderQueue<MapSceneRenderer.RenderPayload>()
        let fog = scene.world.fog

        if let world = renderResources.world {
            queue.submit(world: world, fog: fog, transform: MapSceneRenderer.RenderPayload.world)
        }

        if !renderResources.skillUnitModels.isEmpty {
            queue.submit(
                bucket: .opaque,
                payload: .world(.models(resources: renderResources.skillUnitModels, fog: fog))
            )
        }

        queue.submit(sprites: renderResources.spriteDrawables, fog: fog, transform: MapSceneRenderer.RenderPayload.sprite)

        let effectPayloads = renderResources.collectEffectPayloads(fog: fog, world: scene)
        queue.submit(effects: effectPayloads, transform: MapSceneRenderer.RenderPayload.effect)

        if let tileSelector = collectTileSelectorPayload(fog: fog) {
            queue.submit(tileSelector: tileSelector, transform: MapSceneRenderer.RenderPayload.tileSelector)
        }

        if let targetSelector = collectTargetSelectorPayload() {
            queue.submit(targetSelector: targetSelector, transform: MapSceneRenderer.RenderPayload.targetSelector)
        }

        queue.submit(combatTexts: collectCombatTextPayloads(), transform: MapSceneRenderer.RenderPayload.combatText)

        return queue
    }

    private func collectTileSelectorPayload(fog: Fog) -> TileSelectorRenderer.RenderPayload? {
        guard let tileSelector = scene.tileSelector, !tileSelector.isExpired,
              let cell = scene.world.mapGrid.cellAt(tileSelector.position) else {
            return nil
        }
        return TileSelectorRenderer.RenderPayload(
            position: tileSelector.position,
            cell: cell,
            fog: fog
        )
    }

    private func collectTargetSelectorPayload() -> TargetSelectorRenderer.RenderPayload? {
        guard let targetSelector = scene.targetSelector,
              let object = scene.world.objects[targetSelector.objectID],
              !object.effectState.contains(.cloak),
              let drawable = renderResources.spriteDrawables.first(where: { $0.objectID == targetSelector.objectID && !$0.isAfterimage }) else {
            return nil
        }
        let spriteTop = drawable.layers
            .flatMap(\.vertices)
            .map(\.position.y)
            .max() ?? 0
        // The ring's lowest point sits 6 pixels above the sprite, and the gem rests 11 pixels above the ring.
        let ringCenterHeight = spriteTop + 6 + 10
        return TargetSelectorRenderer.RenderPayload(
            worldPosition: drawable.worldPosition,
            ringCenterHeight: ringCenterHeight,
            gemTopHeight: ringCenterHeight + 10 + 11 + 10 - targetSelector.gemDrop
        )
    }


    private func collectCombatTextPayloads() -> [CombatTextRenderer.RenderPayload] {
        guard let combatTextGlyphSet = renderResources.combatTextGlyphSet,
              let combatTextTexture = renderResources.combatTextTexture else {
            return []
        }

        // A target shows one combo text at a time: the newest one that has started
        // hides the ones before it.
        let comboTexts = scene.world.combatTexts
            .filter { $0.kind.isCombo && $0.isStarted }
            .map { ($0.target.objectID, $0) }
        let latestComboTexts = Dictionary(
            comboTexts,
            uniquingKeysWith: { current, next in
                next.elapsedTicks <= current.elapsedTicks ? next : current
            }
        )

        return scene.world.combatTexts
            .filter { combatText in
                if combatText.kind.isCombo, let latestComboText = latestComboTexts[combatText.target.objectID] {
                    combatText === latestComboText
                } else {
                    true
                }
            }
            .compactMap { combatText -> CombatTextRenderer.RenderPayload? in
                guard combatText.isVisible else {
                    return nil
                }

                let mesh = CombatTextMesh(
                    for: combatText,
                    glyphSet: combatTextGlyphSet,
                    scale: combatText.scale,
                    alpha: combatText.alpha
                )
                guard !mesh.vertices.isEmpty else {
                    return nil
                }

                return CombatTextRenderer.RenderPayload(
                    vertices: mesh.vertices,
                    worldPosition: combatText.worldPosition,
                    texture: combatTextTexture
                )
            }
    }
}
