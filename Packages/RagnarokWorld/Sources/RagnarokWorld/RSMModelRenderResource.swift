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
    let hasAnyKeyframes: Bool
    let instanceCount: Int
    let instanceBuffer: (any MTLBuffer)?

    var light: WorldLight

    private var animator: RSMModelAnimator?
    private let staticBoneMatrices: [RSMModelBoneUniforms]

    var boneMatrices: [RSMModelBoneUniforms] {
        animator?.boneMatrices ?? staticBoneMatrices
    }

    public convenience init(
        device: any MTLDevice,
        asset: RSMModelRenderAsset,
        light: WorldLight,
        textureCache: MetalTextureCache? = nil
    ) {
        self.init(
            device: device,
            prototype: asset,
            instances: [asset.instance],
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

        self.shadeType = asset.shadeType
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

        let hasAnyKeyframes = asset.nodes.contains { node in
            !node.positionKeyframes.isEmpty || !node.rotationKeyframes.isEmpty || !node.scaleKeyframes.isEmpty
        }
        self.hasAnyKeyframes = hasAnyKeyframes

        let initialAnimator = RSMModelAnimator(asset: asset)
        if hasAnyKeyframes {
            self.animator = initialAnimator
            self.staticBoneMatrices = []
        } else {
            self.animator = nil
            self.staticBoneMatrices = initialAnimator.boneMatrices
        }

        self.instanceCount = instances.count
        self.instanceBuffer = Self.makeInstanceBuffer(device: device, asset: asset, instances: instances)

        self.light = light
    }

    public func tick() {
        animator?.step(tickRate: FrameTimer.defaultTickRate)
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
