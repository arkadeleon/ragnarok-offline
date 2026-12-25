//
//  RSMModelRenderer.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2020/6/29.
//

import Foundation
import Metal
import RagnarokRenderAssets
import RagnarokRendering
import simd

struct RSMModelVertexUniforms {
    var modelMatrix: simd_float4x4
    var viewMatrix: simd_float4x4
    var projectionMatrix: simd_float4x4

    var lightDirection: SIMD3<Float>
    var lightAmbient: SIMD3<Float>
    var lightDiffuse: SIMD3<Float>
    var weatherLightColor: SIMD3<Float>

    var shadeType: Int32
}

struct RSMModelFragmentUniforms {
    var fogUse: Int32
    var fogNear: Float
    var fogFar: Float
    var fogColor: SIMD3<Float>
}

struct RSMModelTextureTransformUniforms {
    var offset: SIMD2<Float>
    var scale: SIMD2<Float>
    var rotation: Float
    var padding: Float = 0

    init(_ transform: RSMModelTextureTransform = .identity) {
        self.offset = [transform.uOffset, transform.vOffset]
        self.scale = [transform.uScale, transform.vScale]
        self.rotation = transform.rotation
    }
}

public final class RSMModelRenderer {
    public let device: any MTLDevice

    private let renderPipelineState: any MTLRenderPipelineState
    private let depthStencilState: (any MTLDepthStencilState)?
    private let clampSamplerState: (any MTLSamplerState)?
    private let repeatSamplerState: (any MTLSamplerState)?

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        let library = try device.makeDefaultLibrary(bundle: .module)

        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "rsmModelVertexShader")
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "rsmModelFragmentShader")
        renderPipelineDescriptor.maxVertexAmplificationCount = configuration.amplificationCount
        renderPipelineDescriptor.colorAttachments[0].pixelFormat = configuration.colorPixelFormat
        renderPipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        renderPipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        renderPipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
        renderPipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        renderPipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        renderPipelineDescriptor.depthAttachmentPixelFormat = configuration.depthStencilPixelFormat
        renderPipelineState = try device.makeRenderPipelineState(descriptor: renderPipelineDescriptor)

        let depthStencilDescriptor = MTLDepthStencilDescriptor()
        depthStencilDescriptor.depthCompareFunction = configuration.depthCompareFunction
        depthStencilDescriptor.isDepthWriteEnabled = true
        depthStencilState = device.makeDepthStencilState(descriptor: depthStencilDescriptor)

        let clampSamplerDescriptor = MTLSamplerDescriptor()
        clampSamplerDescriptor.magFilter = .linear
        clampSamplerDescriptor.minFilter = .linear
        clampSamplerDescriptor.mipFilter = .linear
        clampSamplerDescriptor.sAddressMode = .clampToEdge
        clampSamplerDescriptor.tAddressMode = .clampToEdge
        clampSamplerState = device.makeSamplerState(descriptor: clampSamplerDescriptor)

        let repeatSamplerDescriptor = MTLSamplerDescriptor()
        repeatSamplerDescriptor.magFilter = .linear
        repeatSamplerDescriptor.minFilter = .linear
        repeatSamplerDescriptor.mipFilter = .linear
        repeatSamplerDescriptor.sAddressMode = .repeat
        repeatSamplerDescriptor.tAddressMode = .repeat
        repeatSamplerState = device.makeSamplerState(descriptor: repeatSamplerDescriptor)
    }

    public func render(
        resources: [RSMModelRenderResource],
        fog: Fog,
        weatherLightColor: SIMD3<Float> = .one,
        modelMatrix: simd_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard !resources.isEmpty else {
            return
        }

        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthStencilState)

        for resource in resources {
            guard !resource.batches.isEmpty else {
                continue
            }

            var vertexUniforms = RSMModelVertexUniforms(
                modelMatrix: modelMatrix,
                viewMatrix: camera.viewMatrix,
                projectionMatrix: camera.projectionMatrix,
                lightDirection: resource.light.direction,
                lightAmbient: resource.light.ambient,
                lightDiffuse: resource.light.diffuse,
                weatherLightColor: weatherLightColor,
                shadeType: resource.geometry.shadeType
            )

            var fragmentUniforms = RSMModelFragmentUniforms(
                fogUse: fog.isEnabled ? 1 : 0,
                fogNear: fog.near,
                fogFar: fog.far,
                fogColor: fog.color
            )

            renderCommandEncoder.setVertexBytes(
                &vertexUniforms,
                length: MemoryLayout<RSMModelVertexUniforms>.stride,
                index: 1
            )
            renderCommandEncoder.setFragmentBytes(
                &fragmentUniforms,
                length: MemoryLayout<RSMModelFragmentUniforms>.stride,
                index: 0
            )

            for batch in resource.batches {
                guard batch.instanceCount > 0,
                      let instanceBuffer = batch.instanceBuffer else {
                    continue
                }

                renderCommandEncoder.setVertexBuffer(instanceBuffer, offset: 0, index: 2)
                renderCommandEncoder.setFrontFacing(batch.isReversed ? .clockwise : .counterClockwise)

                let boneUniforms = batch.boneUniforms

                for node in resource.geometry.nodes {
                    guard node.nodeIndex < boneUniforms.count else {
                        continue
                    }

                    var bone = boneUniforms[node.nodeIndex]
                    renderCommandEncoder.setVertexBytes(&bone, length: MemoryLayout<RSMModelBoneUniforms>.stride, index: 3)

                    let nodeTextureTransforms = node.nodeIndex < batch.textureTransforms.count
                        ? batch.textureTransforms[node.nodeIndex]
                        : [:]

                    for mesh in node.meshes where mesh.vertexCount > 0 {
                        renderCommandEncoder.setCullMode(mesh.isTwoSided ? .none : .back)

                        let activeTextureTransform = nodeTextureTransforms[mesh.textureIndex]
                        var textureTransform = RSMModelTextureTransformUniforms(
                            activeTextureTransform ?? .identity
                        )
                        renderCommandEncoder.setVertexBytes(
                            &textureTransform,
                            length: MemoryLayout<RSMModelTextureTransformUniforms>.stride,
                            index: 4
                        )

                        renderCommandEncoder.setVertexBuffer(mesh.vertexBuffer, offset: 0, index: 0)
                        renderCommandEncoder.setFragmentTexture(mesh.texture, index: 0)
                        renderCommandEncoder.setFragmentSamplerState(
                            activeTextureTransform != nil ? repeatSamplerState : clampSamplerState,
                            index: 0
                        )

                        renderCommandEncoder.drawPrimitives(
                            type: .triangle,
                            vertexStart: 0,
                            vertexCount: mesh.vertexCount,
                            instanceCount: batch.instanceCount
                        )
                    }
                }
            }
        }

        renderCommandEncoder.setCullMode(.none)
        renderCommandEncoder.setFrontFacing(.counterClockwise)
    }
}
