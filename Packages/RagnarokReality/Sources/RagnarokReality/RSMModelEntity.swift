//
//  RSMModelEntity.swift
//  RagnarokReality
//
//  Created by Leon Li on 2025/2/26.
//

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

        let scale = 2 / modelAsset.boundingBox.range.max()
        transform.scale = [scale, scale, scale]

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
        if !nodeMeshes.isEmpty {
            var descriptors: [MeshDescriptor] = []
            descriptors.reserveCapacity(nodeMeshes.count)
            for (index, nodeMesh) in nodeMeshes.enumerated() {
                var descriptor = MeshDescriptor(name: nodeMesh.textureName)
                descriptor.positions = MeshBuffer(nodeMesh.vertices.map(\.position))
                descriptor.normals = MeshBuffer(nodeMesh.vertices.map(\.normal))
                descriptor.textureCoordinates = MeshBuffer(nodeMesh.vertices.map {
                    [$0.textureCoordinate.x, 1 - $0.textureCoordinate.y]
                })

                let indices = (0..<descriptor.positions.count).map(UInt32.init)
                descriptor.primitives = .triangles(indices + indices.reversed())

                descriptor.materials = .allFaces(UInt32(index))

                descriptors.append(descriptor)
            }

            let mesh = try await MeshResource(from: descriptors)

            let materials = nodeMeshes.map { nodeMesh -> any Material in
                if let texture = textures[nodeMesh.textureName] {
                    var material = PhysicallyBasedMaterial()
                    material.baseColor = PhysicallyBasedMaterial.BaseColor(texture: MaterialParameters.Texture(texture))
                    material.roughness = PhysicallyBasedMaterial.Roughness(floatLiteral: 0.8)
                    material.opacityThreshold = 0.9999
                    material.blending = .transparent(opacity: 1.0)
                    return material
                } else {
                    return SimpleMaterial()
                }
            }

            components.set(ModelComponent(mesh: mesh, materials: materials))
        }

        for child in childrenByParentIndex[node.index] ?? [] {
            let childEntity = try await Entity(
                from: child,
                childrenByParentIndex: childrenByParentIndex,
                textures: textures
            )
            addChild(childEntity)
        }
    }
}
