//
//  RSMModelGeometry.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/12/22.
//

import Metal
import RagnarokRenderAssets
import RagnarokRendering
import simd

/// Shared GPU buffers, textures, and compiled node metadata for a single `RSMModelRenderAsset`.
public final class RSMModelGeometry {
    struct Mesh {
        var textureIndex: Int
        var isTwoSided: Bool
        var vertexCount: Int
        var vertexBuffer: (any MTLBuffer)?
        var texture: (any MTLTexture)?
    }

    struct Node {
        var nodeIndex: Int
        var meshes: [RSMModelGeometry.Mesh]
    }

    let shadeType: Int32
    let assetTransformMatrix: simd_float4x4
    let assetNodes: [RSMModelNode]
    let animation: RSMModelAnimation?
    let nodes: [RSMModelGeometry.Node]
    let restBoneUniforms: [RSMModelBoneUniforms]
    let restTextureTransforms: [[Int : RSMModelTextureTransform]]

    public init(
        device: any MTLDevice,
        asset: RSMModelRenderAsset,
        textureCache: MetalTextureCache? = nil
    ) {
        let textureCache = textureCache ?? MetalTextureCache(device: device)

        self.shadeType = asset.shadeType.rawValue
        self.assetTransformMatrix = asset.assetTransformMatrix
        self.assetNodes = asset.nodes
        self.animation = asset.animation
        self.nodes = asset.nodes.map { node in
            Node(
                nodeIndex: node.index,
                meshes: node.meshes.map { mesh in
                    Mesh(
                        textureIndex: mesh.textureIndex,
                        isTwoSided: mesh.isTwoSided,
                        vertexCount: mesh.vertices.count,
                        vertexBuffer: mesh.vertices.isEmpty ? nil : device.makeBuffer(
                            bytes: mesh.vertices,
                            length: mesh.vertices.count * MemoryLayout<RSMModelVertex>.stride,
                            options: []
                        ),
                        texture: textureCache.texture(
                            forName: mesh.textureName,
                            image: asset.textureImages[mesh.textureName],
                            mipmapped: true
                        )
                    )
                }
            )
        }

        var worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: asset.nodes.count)
        var restBoneUniforms = [RSMModelBoneUniforms](
            repeating: RSMModelBoneUniforms(
                boneMatrix: matrix_identity_float4x4,
                boneNormalMatrix: matrix_identity_float3x3
            ),
            count: asset.nodes.count
        )
        for node in asset.nodes {
            let parentWorldTransform = node.parentIndex.map { worldTransforms[$0] } ?? matrix_identity_float4x4
            let worldMatrix = parentWorldTransform * node.restMatrix
            worldTransforms[node.index] = worldMatrix
            restBoneUniforms[node.index] = RSMModelBoneUniforms(
                boneMatrix: worldMatrix,
                boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
            )
        }
        self.restBoneUniforms = restBoneUniforms

        if let animation = asset.animation, animation.tracks.contains(where: \.hasTextureAnimations) {
            self.restTextureTransforms = asset.nodes.indices.map {
                animation.sampleTextureTransforms(forNodeAt: $0, atFrame: 0)
            }
        } else {
            self.restTextureTransforms = []
        }
    }
}
