//
//  RSMModelRenderResource.swift
//  RagnarokRendering
//
//  Created by Leon Li on 2026/3/23.
//

import Metal
import RagnarokCore
import RagnarokRenderAssets
import RagnarokShaders
import simd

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

    let asset: RSMModelRenderAsset
    let nodes: [RSMModelRenderResource.NodeResource]
    let hasAnyKeyframes: Bool
    let instanceCount: Int
    let instanceBuffer: (any MTLBuffer)?

    var light: WorldLight

    private var animator: RSMModelAnimator?
    private let staticBoneMatrices: [ModelBoneUniforms]

    var boneMatrices: [ModelBoneUniforms] {
        animator?.boneMatrices ?? staticBoneMatrices
    }

    public convenience init(device: any MTLDevice, asset: RSMModelRenderAsset, light: WorldLight) {
        self.init(device: device, prototype: asset, instances: [asset.instance], light: light)
    }

    public init(device: any MTLDevice, prototype asset: RSMModelRenderAsset, instances: [RSMModelInstance], light: WorldLight) {
        let textures = Self.makeTextures(from: asset, device: device)
        let textureNamespace = Self.textureNamespace(for: asset)

        self.asset = asset
        self.nodes = asset.nodes.map { node in
            NodeResource(
                nodeIndex: node.index,
                meshes: node.meshes.map { mesh in
                    MeshResource(
                        vertexCount: mesh.vertices.count,
                        vertexBuffer: mesh.vertices.isEmpty ? nil : device.makeBuffer(
                            bytes: mesh.vertices,
                            length: mesh.vertices.count * MemoryLayout<ModelVertex>.stride,
                            options: []
                        ),
                        texture: textures[textureNamespace + mesh.textureName]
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

    public func stepOneTick() {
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
            return ModelInstanceUniforms(
                modelMatrix: modelMatrix,
                normalMatrix: simd_float3x3(modelMatrix).inverse.transpose
            )
        }

        return device.makeBuffer(
            bytes: instanceUniforms,
            length: instanceUniforms.count * MemoryLayout<ModelInstanceUniforms>.stride,
            options: []
        )
    }

    private static func makeTextures(
        from asset: RSMModelRenderAsset,
        device: any MTLDevice
    ) -> [String : any MTLTexture] {
        var textures: [String : any MTLTexture] = [:]

        let namespace = textureNamespace(for: asset)
        for (textureName, textureImage) in asset.textureImages {
            let namespacedTextureName = namespace + textureName
            if textures[namespacedTextureName] != nil {
                continue
            }

            let texture = MetalTextureFactory.makeTexture(
                from: textureImage,
                mipmapped: true,
                device: device,
                label: namespacedTextureName
            )
            if let texture {
                textures[namespacedTextureName] = texture
            }
        }

        return textures
    }

    private static func textureNamespace(for asset: RSMModelRenderAsset) -> String {
        "\(asset.name)::"
    }
}
