//
//  MapSceneSkillUnit.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/1.
//

import Foundation
import RagnarokConstants
import RagnarokEffects
import RagnarokModels
import simd

@MainActor
final class MapSceneSkillUnit {
    let objectID: GameObjectID
    let creatorObjectID: GameObjectID

    var rawUnitID: Int
    var unitID: SkillUnitID? {
        SkillUnitID(rawValue: rawUnitID)
    }

    var gridPosition: SIMD2<Int>
    var worldPosition: SIMD3<Float>
    var range: Int
    var level: Int
    var isVisible: Bool

    var effectTimerTicks: Int = 36000
    var hasSpawnedOnce: Bool = false
    var hasLaunchedKeepAliveEffect: Bool = false
    var detonationEffectID: EffectID?

    var modelName: String?
    var modelAnimationStartTime: TimeInterval?

    init(
        objectID: GameObjectID,
        creatorObjectID: GameObjectID,
        rawUnitID: Int,
        gridPosition: SIMD2<Int>,
        worldPosition: SIMD3<Float>,
        range: Int,
        level: Int,
        isVisible: Bool
    ) {
        self.objectID = objectID
        self.creatorObjectID = creatorObjectID
        self.rawUnitID = rawUnitID
        self.gridPosition = gridPosition
        self.worldPosition = worldPosition
        self.range = range
        self.level = level
        self.isVisible = isVisible
    }
}
