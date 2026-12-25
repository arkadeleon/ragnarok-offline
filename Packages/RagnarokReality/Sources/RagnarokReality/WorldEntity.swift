//
//  WorldEntity.swift
//  RagnarokReality
//
//  Created by Leon Li on 2025/2/26.
//

import Foundation
import RagnarokCore
import RagnarokRenderAssets
import RealityKit

extension Entity {
    public convenience init(from worldAsset: WorldAsset) async throws {
        self.init()

        // MARK: - Ground Entity

        metric.beginMeasuring("Load ground entity")

        let groundEntity = try await Entity(from: worldAsset.ground)
        addChild(groundEntity, preservingWorldTransform: true)

        metric.endMeasuring("Load ground entity")

        // MARK: - Water Entity

        let waterEntity = try await Entity(from: worldAsset.water)
        addChild(waterEntity, preservingWorldTransform: true)

        // MARK: - Prototype Model Entities

        metric.beginMeasuring("Load prototype model entities")

        var modelEntitiesByName: [String : Entity] = [:]
        for modelGroup in worldAsset.modelGroups {
            do {
                let modelEntity = try await Entity(from: modelGroup.prototype)
                modelEntitiesByName[modelGroup.prototype.name] = modelEntity
            } catch {
                logger.warning("\(error)")
            }
        }

        metric.endMeasuring("Load prototype model entities")

        // MARK: - Model Entities

        metric.beginMeasuring("Load model entities")

        for modelGroup in worldAsset.modelGroups {
            guard let modelEntity = modelEntitiesByName[modelGroup.prototype.name] else {
                continue
            }

            for instance in modelGroup.instances {
                let clonedModelEntity = modelEntity.clone(recursive: true)
                clonedModelEntity.transform = Transform(matrix: instance.matrix)
                if instance.isReversed {
                    clonedModelEntity.setRSMFaceCulling(isReversed: true)
                }
                clonedModelEntity.playRSMAnimation(
                    playbackMode: instance.playbackMode,
                    speed: instance.animationSpeed
                )
                addChild(clonedModelEntity, preservingWorldTransform: true)
            }
        }

        metric.endMeasuring("Load model entities")
    }
}
