//
//  MapWorld.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import RagnarokCore
import RagnarokModels
import RagnarokRenderAssets
import RagnarokRendering
import RagnarokResources
import simd

@MainActor
final class MapWorld {
    let mapGrid: MapGrid
    let pathFinder: PathFinder

    var fog = Fog()
    var sounds: [MapSceneSound] = []

    let player: MapSceneMapObject
    var objects: [GameObjectID : MapSceneMapObject] = [:]
    var items: [GameObjectID : MapSceneDroppedItem] = [:]
    var skillUnits: [GameObjectID : MapSceneSkillUnit] = [:]

    var combatTexts: [CombatText] = []

    init(
        mapGrid: MapGrid,
        account: AccountInfo,
        character: CharacterInfo,
        playerPosition: SIMD2<Int>
    ) {
        self.mapGrid = mapGrid
        self.pathFinder = PathFinder(mapGrid: mapGrid)
        self.player = MapSceneMapObject(
            account: account,
            character: character,
            gridPosition: playerPosition,
            worldPosition: mapGrid.worldPosition(for: playerPosition),
            direction: .south,
            headDirection: .lookForward
        )
    }

    func updateObjects(atTime currentTime: TimeInterval, deltaTime: TimeInterval = 0) {
        for object in objects.values {
            object.update(atTime: currentTime, deltaTime: deltaTime, mapGrid: mapGrid)
        }
    }

    func vanishedObjectIDs(atTime currentTime: TimeInterval) -> [GameObjectID] {
        objects.compactMap { objectID, object in
            object.death?.isVanished(atTime: currentTime) == true ? objectID : nil
        }
    }

    func removeExpiredCombatTexts(atTime currentTime: TimeInterval) {
        combatTexts.removeAll { combatText in
            combatText.isExpired(atTime: currentTime)
        }
    }

    func clear(includingSounds: Bool) {
        if includingSounds {
            sounds.removeAll()
        }
        objects.removeAll()
        items.removeAll()
        skillUnits.removeAll()
        combatTexts.removeAll()
    }
}
