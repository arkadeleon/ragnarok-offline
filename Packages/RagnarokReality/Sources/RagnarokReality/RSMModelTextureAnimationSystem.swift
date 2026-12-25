//
//  RSMModelTextureAnimationSystem.swift
//  RagnarokReality
//
//  Created by Leon Li on 2026/12/23.
//

import Foundation
import RagnarokRenderAssets
import RealityKit
import simd

public final class RSMModelTextureAnimationSystem: System {
    private static let query = EntityQuery(where: .has(RSMModelTextureAnimationComponent.self) && .has(ModelComponent.self))

    public init(scene: Scene) {
    }

    public func update(context: SceneUpdateContext) {
        let deltaTime = context.deltaTime
        guard deltaTime > 0 else {
            return
        }

        for entity in context.entities(matching: Self.query, updatingSystemWhen: .rendering) {
            guard var textureAnimation = entity.components[RSMModelTextureAnimationComponent.self],
                  !textureAnimation.playbackState.isFinished,
                  var modelComponent = entity.components[ModelComponent.self] else {
                continue
            }

            textureAnimation.playbackState.advance(deltaTime: deltaTime)
            entity.components.set(textureAnimation)

            let transforms = textureAnimation.animation.sampleTextureTransforms(
                forNodeAt: textureAnimation.nodeIndex,
                atFrame: textureAnimation.playbackState.currentFrame
            )
            guard !transforms.isEmpty else {
                continue
            }

            var didModifyMaterials = false
            for (materialIndex, textureIndex) in textureAnimation.materialTextureIndices.enumerated() {
                guard materialIndex < modelComponent.materials.count,
                      let transform = transforms[textureIndex],
                      var material = modelComponent.materials[materialIndex] as? PhysicallyBasedMaterial else {
                    continue
                }

                let rotation = -transform.rotation
                let scale: SIMD2<Float> = [transform.uScale, transform.vScale]
                let c = cos(rotation)
                let s = sin(rotation)
                let scaledHalf = scale * 0.5
                let rotatedHalf: SIMD2<Float> = [
                    c * scaledHalf.x - s * scaledHalf.y,
                    s * scaledHalf.x + c * scaledHalf.y,
                ]
                let offset: SIMD2<Float> = [
                    0.5 - rotatedHalf.x + transform.uOffset,
                    0.5 - rotatedHalf.y - transform.vOffset,
                ]

                material.textureCoordinateTransform = PhysicallyBasedMaterial.TextureCoordinateTransform(
                    offset: offset,
                    scale: scale,
                    rotation: rotation
                )
                modelComponent.materials[materialIndex] = material
                didModifyMaterials = true
            }

            if didModifyMaterials {
                entity.components.set(modelComponent)
            }
        }
    }
}
