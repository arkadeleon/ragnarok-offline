//
//  RSMModelRenderResource.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2026/3/23.
//

import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokRendering
import simd

struct RSMModelInstanceUniforms {
    var modelMatrix: simd_float4x4
    var normalMatrix: simd_float3x3
    var tintColor: SIMD4<Float>
}

struct RSMModelBoneUniforms {
    var boneMatrix: simd_float4x4
    var boneNormalMatrix: simd_float3x3
}

public class RSMModelRenderResource {
    struct MeshResource {
        let vertexCount: Int
        let vertexBuffer: (any MTLBuffer)?
        let texture: (any MTLTexture)?
    }

    struct NodeResource {
        let nodeIndex: Int
        let meshes: [RSMModelRenderResource.MeshResource]
    }

    let shadeType: Int32
    let nodes: [RSMModelRenderResource.NodeResource]
    let hasAnyAnimation: Bool
    let instanceCount: Int
    let instanceBuffer: (any MTLBuffer)?

    var light: WorldLight

    private let assetNodes: [RSMModelNode]
    private let animation: RSMModelAnimation?
    private var playbackState: RSMModelPlaybackState?
    private(set) var boneMatrices: [RSMModelBoneUniforms]

    public convenience init(
        device: any MTLDevice,
        asset: RSMModelRenderAsset,
        instance: RSMModelInstance,
        light: WorldLight,
        textureCache: MetalTextureCache? = nil
    ) {
        self.init(
            device: device,
            prototype: asset,
            instances: [instance],
            light: light,
            textureCache: textureCache
        )
    }

    public init(
        device: any MTLDevice,
        prototype asset: RSMModelRenderAsset,
        instances: [RSMModelInstance],
        light: WorldLight,
        textureCache: MetalTextureCache? = nil
    ) {
        let textureCache = textureCache ?? MetalTextureCache(device: device)

        self.shadeType = asset.shadeType.rawValue
        self.assetNodes = asset.nodes
        self.nodes = asset.nodes.map { node in
            NodeResource(
                nodeIndex: node.index,
                meshes: node.meshes.map { mesh in
                    MeshResource(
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

        self.hasAnyAnimation = asset.hasAnyAnimation
        self.animation = asset.animation

        if let animation = asset.animation {
            let firstInstance = instances.first
            let playbackState = RSMModelPlaybackState(
                animation: animation,
                playbackMode: firstInstance?.playbackMode ?? .loop,
                speed: firstInstance?.animationSpeed ?? 1
            )
            self.playbackState = playbackState
            let pose = animation.evaluatePose(nodes: asset.nodes, atFrame: playbackState.currentFrame)
            self.boneMatrices = pose.nodeWorldMatrices.map { worldMatrix in
                RSMModelBoneUniforms(
                    boneMatrix: worldMatrix,
                    boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
                )
            }
        } else {
            self.playbackState = nil
            var worldTransforms = [simd_float4x4](repeating: matrix_identity_float4x4, count: asset.nodes.count)
            var restBoneMatrices = [RSMModelBoneUniforms](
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
                restBoneMatrices[node.index] = RSMModelBoneUniforms(
                    boneMatrix: worldMatrix,
                    boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
                )
            }
            self.boneMatrices = restBoneMatrices
        }

        self.instanceCount = instances.count
        self.instanceBuffer = Self.makeInstanceBuffer(device: device, asset: asset, instances: instances)

        self.light = light
    }

    public func tick() {
        guard let animation, var playbackState else {
            return
        }
        playbackState.step(tickRate: FrameTimer.defaultTickRate)
        self.playbackState = playbackState
        let pose = animation.evaluatePose(nodes: assetNodes, atFrame: playbackState.currentFrame)
        self.boneMatrices = pose.nodeWorldMatrices.map { worldMatrix in
            RSMModelBoneUniforms(
                boneMatrix: worldMatrix,
                boneNormalMatrix: simd_float3x3(worldMatrix).inverse.transpose
            )
        }
    }
}

extension RSMModelRenderResource {
    private static func makeInstanceBuffer(
        device: any MTLDevice,
        asset: RSMModelRenderAsset,
        instances: [RSMModelInstance]
    ) -> (any MTLBuffer)? {
        guard !instances.isEmpty else {
            return nil
        }

        let instanceUniforms = instances.map { instance in
            let modelMatrix = instance.matrix * asset.assetTransformMatrix
            return RSMModelInstanceUniforms(
                modelMatrix: modelMatrix,
                normalMatrix: simd_float3x3(modelMatrix).inverse.transpose,
                tintColor: .one
            )
        }

        return device.makeBuffer(
            bytes: instanceUniforms,
            length: instanceUniforms.count * MemoryLayout<RSMModelInstanceUniforms>.stride,
            options: []
        )
    }
}
