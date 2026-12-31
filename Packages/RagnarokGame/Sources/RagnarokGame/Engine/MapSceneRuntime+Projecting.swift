//
//  MapSceneRuntime+Projecting.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/4/9.
//

import CoreGraphics
import RagnarokRendering
import simd

public enum HitTestResult: Sendable {
    case mapObject(objectID: GameObjectID)
    case mapItem(objectID: GameObjectID)
    case ground(position: SIMD2<Int>)
}

extension MapSceneRuntime {

    /// Projects a world position into view coordinates with a top-left origin.
    func project(_ worldPosition: SIMD3<Float>, camera: RenderCamera, in bounds: CGRect) -> CGPoint? {
        guard bounds.width > 0, bounds.height > 0 else {
            return nil
        }

        let clipPosition = camera.projectionMatrix * camera.viewMatrix * SIMD4<Float>(worldPosition, 1)
        guard clipPosition.w > 0 else {
            return nil
        }

        let ndcX = clipPosition.x / clipPosition.w
        let ndcY = clipPosition.y / clipPosition.w

        let x = CGFloat(ndcX * 0.5 + 0.5) * bounds.width
        let y = CGFloat(0.5 - ndcY * 0.5) * bounds.height
        return CGPoint(
            x: (x * 2).rounded() / 2,
            y: (y * 2).rounded() / 2
        )
    }

    /// Recomputes projected screen positions for in-world object overlays.
    func updateOverlays(camera: RenderCamera, bounds: CGRect) {
        let cameraUp = SIMD3<Float>(
            camera.viewMatrix[0][1],
            camera.viewMatrix[1][1],
            camera.viewMatrix[2][1]
        )
        let pixelRatio: Float = 1.0 / 32.0
        // Official client offsets are authored in 480p UI units and divided by g_heightScale (1.34 / 768).
        let overlayUnit: Float = (768.0 / (480.0 * 1.34)) * pixelRatio
        let visibleBounds = bounds.insetBy(dx: -120, dy: -120)
        let targetObjectID = scene.targetSelector?.objectID

        var overlays: [MapObjectOverlay] = []

        for object in scene.world.objects.values where !object.effectState.contains(.cloak) {
            let showsHPBar = object.showsHPSPBar && object.maxHp > 0
            let showsName = object.objectID == targetObjectID && !object.name.isEmpty
            let castProgress = object.cast?.progress
            let objectChat = object.chat

            guard showsHPBar || showsName || castProgress != nil || objectChat != nil else {
                continue
            }

            var hpBar: MapObjectOverlay.HPBar?
            var hpBarPosition: CGPoint?
            if showsHPBar {
                let anchor = object.worldPosition + cameraUp * (-12 * overlayUnit)
                if let point = project(anchor, camera: camera, in: bounds), visibleBounds.contains(point) {
                    hpBar = MapObjectOverlay.HPBar(
                        hp: object.hp,
                        maxHp: object.maxHp,
                        sp: object.sp,
                        maxSp: object.maxSp,
                        objectType: object.type
                    )
                    hpBarPosition = point
                }
            }

            var name: MapObjectOverlay.Name?
            var namePosition: CGPoint?
            if showsName {
                let anchor = object.worldPosition + cameraUp * (-20 * overlayUnit)
                if var point = project(anchor, camera: camera, in: bounds), visibleBounds.contains(point) {
                    if let hpBar, let hpBarPosition {
                        let barHeight: CGFloat = hpBar.maxSp > 0 ? 9 : 5
                        point.y = max(point.y, hpBarPosition.y + barHeight + 2)
                    }
                    let displayName = String(object.name.prefix(while: { $0 != "#" }))
                    if !displayName.isEmpty {
                        name = MapObjectOverlay.Name(text: displayName, objectType: object.type)
                        namePosition = point
                    }
                }
            }

            var castBarPosition: CGPoint?
            var resolvedCastProgress: Float?
            if let castProgress {
                let anchor = object.worldPosition + cameraUp * (81 * overlayUnit)
                if let point = project(anchor, camera: camera, in: bounds), visibleBounds.contains(point) {
                    resolvedCastProgress = castProgress
                    castBarPosition = point
                }
            }

            var chat: MapObjectOverlay.Chat?
            var chatPosition: CGPoint?
            if let objectChat {
                let anchor = object.worldPosition + cameraUp * (81 * overlayUnit)
                if let point = project(anchor, camera: camera, in: bounds), visibleBounds.contains(point) {
                    chat = MapObjectOverlay.Chat(message: objectChat.message, color: objectChat.color)
                    chatPosition = point
                }
            }

            guard hpBar != nil || name != nil || resolvedCastProgress != nil || chat != nil else {
                continue
            }

            overlays.append(
                MapObjectOverlay(
                    id: object.objectID,
                    hpBar: hpBar,
                    hpBarPosition: hpBarPosition,
                    name: name,
                    namePosition: namePosition,
                    castProgress: resolvedCastProgress,
                    castBarPosition: castBarPosition,
                    chat: chat,
                    chatPosition: chatPosition
                )
            )
        }

        overlays.sort(by: { $0.id < $1.id })
        overlayState.update(overlays: overlays)
    }

    /// Selects the next target among the objects drawn inside the viewport.
    func selectNextTarget() {
        guard let lastCamera else {
            return
        }

        let viewProjectionMatrix = lastCamera.projectionMatrix * lastCamera.viewMatrix
        scene.selectNextTarget { object in
            let clipPosition = viewProjectionMatrix * SIMD4<Float>(object.worldPosition, 1)
            guard clipPosition.w > 0 else {
                return false
            }

            return abs(clipPosition.x) <= clipPosition.w && abs(clipPosition.y) <= clipPosition.w
        }
    }

    /// Searches for objects along a ray through the world.
    func hitTest(_ ray: Ray) -> HitTestResult? {
        let objectIDs = spriteHits(ray)

        if let objectID = objectIDs.first(where: { scene.world.objects[$0]?.isDead == false }) {
            return .mapObject(objectID: objectID)
        }

        if let objectID = objectIDs.first(where: { scene.world.items[$0] != nil }) {
            return .mapItem(objectID: objectID)
        }

        if let position = scene.world.mapGrid.rayHit(ray) {
            return .ground(position: position)
        }

        return nil
    }

    /// The objects whose sprite the ray passes through, nearest first.
    private func spriteHits(_ ray: Ray) -> [GameObjectID] {
        guard let lastCamera else {
            return []
        }

        var distances: [GameObjectID : Float] = [:]
        for drawable in renderResources.spriteDrawables where drawable.isVisible && !drawable.isAfterimage {
            guard let bounds = spriteBounds(for: drawable) else {
                continue
            }

            // Items are too small to tap reliably; everything else is already big enough.
            let minimumSize: Float = scene.world.items[drawable.objectID] != nil ? 30 : 0
            guard let distance = hitDistance(ray, bounds: bounds, minimumSize: minimumSize, camera: lastCamera) else {
                continue
            }
            distances[drawable.objectID] = distance
        }

        return distances.sorted { $0.value < $1.value }.map(\.key)
    }

    private func spriteBounds(for drawable: SpriteDrawable) -> SpriteBounds? {
        var minimum = SIMD2<Float>(repeating: .infinity)
        var maximum = SIMD2<Float>(repeating: -.infinity)

        for layer in drawable.layers {
            for vertex in layer.vertices {
                minimum = simd_min(minimum, vertex.position)
                maximum = simd_max(maximum, vertex.position)
            }
        }

        guard minimum.x < maximum.x, minimum.y < maximum.y else {
            return nil
        }

        return SpriteBounds(
            anchor: drawable.worldPosition,
            minimum: minimum,
            maximum: maximum
        )
    }

    /// The distance along the ray at which it crosses the sprite, if it does at all.
    private func hitDistance(
        _ ray: Ray,
        bounds: SpriteBounds,
        minimumSize: Float,
        camera: RenderCamera
    ) -> Float? {
        let right = SIMD3<Float>(
            camera.viewMatrix[0][0],
            camera.viewMatrix[1][0],
            camera.viewMatrix[2][0]
        )
        let up = SIMD3<Float>(
            camera.viewMatrix[0][1],
            camera.viewMatrix[1][1],
            camera.viewMatrix[2][1]
        )
        let backward = SIMD3<Float>(
            camera.viewMatrix[0][2],
            camera.viewMatrix[1][2],
            camera.viewMatrix[2][2]
        )
        let forward = -backward

        // The sprite faces the camera, so cross the ray with the plane it stands on.
        let denominator = simd_dot(ray.direction, forward)
        guard abs(denominator) > .leastNonzeroMagnitude else {
            return nil
        }

        let distance = simd_dot(bounds.anchor - ray.origin, forward) / denominator
        guard distance > 0 else {
            return nil
        }

        let scale: Float = 1.0 / 32.0
        let offset = ray.point(atDistance: distance) - bounds.anchor
        let spritePoint = SIMD2<Float>(simd_dot(offset, right), simd_dot(offset, up)) / scale

        let minimumExtent = ray.pointWidth * distance * minimumSize / 2 / scale
        let extent = simd_max(bounds.extent, SIMD2<Float>(repeating: minimumExtent))

        guard abs(spritePoint.x - bounds.center.x) <= extent.x,
              abs(spritePoint.y - bounds.center.y) <= extent.y else {
            return nil
        }

        return distance
    }
}

/// The bounds of an object's sprite, in sprite space around its world anchor.
private struct SpriteBounds {
    var anchor: SIMD3<Float>
    var minimum: SIMD2<Float>
    var maximum: SIMD2<Float>

    var center: SIMD2<Float> {
        (minimum + maximum) / 2
    }

    var extent: SIMD2<Float> {
        (maximum - minimum) / 2
    }
}
