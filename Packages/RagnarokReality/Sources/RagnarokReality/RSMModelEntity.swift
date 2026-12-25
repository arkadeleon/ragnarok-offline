//
//  RSMModelEntity.swift
//  RagnarokReality
//
//  Created by Leon Li on 2025/2/26.
//

import Foundation
import RagnarokCore
import RagnarokRenderAssets
import RealityKit
import simd

extension Entity {
    public convenience init(from modelAsset: RSMModelRenderAsset) async throws {
        let textures = await withTaskGroup(
            of: (String, TextureResource?).self,
            returning: [String : TextureResource].self
        ) { taskGroup in
            for (textureName, textureImage) in modelAsset.textureImages {
                taskGroup.addTask {
                    let texture = try? await TextureResource(
                        image: textureImage,
                        withName: textureName,
                        options: TextureResource.CreateOptions(semantic: .raw)
                    )
                    return (textureName, texture)
                }
            }

            var textures: [String : TextureResource] = [:]
            for await (textureName, texture) in taskGroup {
                textures[textureName] = texture
            }
            return textures
        }

        self.init()
        name = modelAsset.name

        var childrenByParentIndex: [Int : [RSMModelNode]] = [:]
        for node in modelAsset.nodes {
            if let parentIndex = node.parentIndex {
                childrenByParentIndex[parentIndex, default: []].append(node)
            }
        }

        if !modelAsset.rootNodeIndices.isEmpty {
            let assetTransformEntity = Entity()
            assetTransformEntity.transform = Transform(matrix: modelAsset.assetTransformMatrix)

            for rootNodeIndex in modelAsset.rootNodeIndices {
                let rootNode = modelAsset.nodes[rootNodeIndex]
                let rootEntity = try await Entity(
                    from: rootNode,
                    childrenByParentIndex: childrenByParentIndex,
                    textures: textures
                )
                assetTransformEntity.addChild(rootEntity)
            }

            addChild(assetTransformEntity)
        }

        if let animation = modelAsset.animation {
            let durationInSeconds = animation.durationInSeconds
            var nodeAnimationResources: [Int : AnimationResource] = [:]
            var hasTextureAnimations = false

            for node in modelAsset.nodes {
                guard node.index < animation.tracks.count else {
                    continue
                }
                let track = animation.tracks[node.index]
                if track.hasTextureAnimations {
                    hasTextureAnimations = true
                }

                guard track.hasTransformKeyframes, durationInSeconds > 0 else {
                    continue
                }

                let sampleRate = 30.0
                let frameCount = max(2, Int(ceil(durationInSeconds * sampleRate)) + 1)
                let frameInterval = Float(durationInSeconds / Double(frameCount - 1))

                var frames: [Transform] = []
                frames.reserveCapacity(frameCount)
                for sampleIndex in 0..<frameCount {
                    let progress = Double(sampleIndex) / Double(frameCount - 1)
                    let frame = progress * Double(animation.durationInFrames)
                    let sampled = animation.sampleLocalTransform(for: node, atFrame: frame)
                    frames.append(
                        Transform(scale: sampled.scale, rotation: sampled.rotation, translation: sampled.position)
                    )
                }

                let sampledAnimation = SampledAnimation(
                    frames: frames,
                    name: node.name,
                    tweenMode: .linear,
                    frameInterval: frameInterval,
                    isAdditive: false,
                    bindTarget: .transform,
                    repeatMode: .none,
                    fillMode: .forwards
                )
                if let resource = try? AnimationResource.generate(with: sampledAnimation) {
                    nodeAnimationResources[node.index] = resource
                }
            }

            if !nodeAnimationResources.isEmpty || hasTextureAnimations {
                components.set(
                    RSMModelAnimationComponent(animation: animation, nodeAnimationResources: nodeAnimationResources)
                )
            }
        }
    }

    private convenience init(
        from node: RSMModelNode,
        childrenByParentIndex: [Int : [RSMModelNode]],
        textures: [String : TextureResource]
    ) async throws {
        self.init()
        name = node.name
        transform = Transform(matrix: node.restMatrix)

        let nodeMeshes = node.meshes.filter { !$0.vertices.isEmpty }
        var materialTextureIndices: [Int] = []

        if !nodeMeshes.isEmpty {
            var descriptors: [MeshDescriptor] = []
            descriptors.reserveCapacity(nodeMeshes.count)
            materialTextureIndices.reserveCapacity(nodeMeshes.count)

            for (index, nodeMesh) in nodeMeshes.enumerated() {
                var descriptor = MeshDescriptor(name: nodeMesh.textureName)
                descriptor.positions = MeshBuffer(nodeMesh.vertices.map(\.position))
                descriptor.normals = MeshBuffer(nodeMesh.vertices.map(\.normal))
                descriptor.textureCoordinates = MeshBuffer(nodeMesh.vertices.map {
                    [$0.textureCoordinate.x, 1 - $0.textureCoordinate.y]
                })

                let indices = (0..<descriptor.positions.count).map(UInt32.init)
                descriptor.primitives = .triangles(indices)
                descriptor.materials = .allFaces(UInt32(index))

                descriptors.append(descriptor)
                materialTextureIndices.append(nodeMesh.textureIndex)
            }

            let mesh = try await MeshResource(from: descriptors)

            let materials = nodeMeshes.map { nodeMesh -> any Material in
                var material = PhysicallyBasedMaterial()
                if let texture = textures[nodeMesh.textureName] {
                    material.baseColor = PhysicallyBasedMaterial.BaseColor(texture: MaterialParameters.Texture(texture))
                }
                material.roughness = PhysicallyBasedMaterial.Roughness(floatLiteral: 0.8)
                material.faceCulling = nodeMesh.isTwoSided ? .none : .back

                let alpha = nodeMesh.vertices.first?.alpha ?? 1
                if alpha < 1 {
                    material.blending = .transparent(opacity: .init(floatLiteral: alpha))
                } else {
                    material.opacityThreshold = 0.9999
                    material.blending = .transparent(opacity: 1.0)
                }
                return material
            }

            components.set(ModelComponent(mesh: mesh, materials: materials))
        }

        components.set(
            RSMModelNodeComponent(nodeIndex: node.index, materialTextureIndices: materialTextureIndices)
        )

        for child in childrenByParentIndex[node.index] ?? [] {
            let childEntity = try await Entity(
                from: child,
                childrenByParentIndex: childrenByParentIndex,
                textures: textures
            )
            addChild(childEntity)
        }
    }

    public func setRSMFaceCulling(isReversed: Bool) {
        if var modelComponent = components[ModelComponent.self] {
            let targetCulling: PhysicallyBasedMaterial.FaceCulling = isReversed ? .front : .back
            var didModifyMaterials = false
            for index in modelComponent.materials.indices {
                guard var material = modelComponent.materials[index] as? PhysicallyBasedMaterial,
                      material.faceCulling != .none,
                      material.faceCulling != targetCulling else {
                    continue
                }
                material.faceCulling = targetCulling
                modelComponent.materials[index] = material
                didModifyMaterials = true
            }
            if didModifyMaterials {
                components.set(modelComponent)
            }
        }

        for child in children {
            child.setRSMFaceCulling(isReversed: isReversed)
        }
    }

    public func playRSMAnimation(playbackMode: RSMModelPlaybackMode = .loop, speed: Float = 1) {
        guard playbackMode != .none,
              speed > 0,
              let animationComponent = components[RSMModelAnimationComponent.self] else {
            return
        }

        applyRSMAnimation(
            animationComponent: animationComponent,
            playbackMode: playbackMode,
            speed: speed
        )
    }

    private func applyRSMAnimation(
        animationComponent: RSMModelAnimationComponent,
        playbackMode: RSMModelPlaybackMode,
        speed: Float
    ) {
        if let nodeComponent = components[RSMModelNodeComponent.self] {
            if let resource = animationComponent.nodeAnimationResources[nodeComponent.nodeIndex] {
                let playbackResource = playbackMode == .loop ? resource.repeat() : resource
                let controller = playAnimation(playbackResource, transitionDuration: 0, startsPaused: false)
                controller.speed = speed
            }

            if nodeComponent.nodeIndex < animationComponent.animation.tracks.count,
               animationComponent.animation.tracks[nodeComponent.nodeIndex].hasTextureAnimations {
                let playbackState = RSMModelPlaybackState(
                    animation: animationComponent.animation,
                    playbackMode: playbackMode,
                    speed: speed
                )
                components.set(
                    RSMModelTextureAnimationComponent(
                        nodeIndex: nodeComponent.nodeIndex,
                        materialTextureIndices: nodeComponent.materialTextureIndices,
                        animation: animationComponent.animation,
                        playbackState: playbackState
                    )
                )
            }
        }

        for child in children {
            child.applyRSMAnimation(animationComponent: animationComponent, playbackMode: playbackMode, speed: speed)
        }
    }
}
