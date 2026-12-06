//
//  GroundRenderer.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2020/7/3.
//

import Foundation
import Metal
import RagnarokRendering
import simd

struct GroundVertexUniforms {
    var modelMatrix: simd_float4x4
    var viewMatrix: simd_float4x4
    var projectionMatrix: simd_float4x4

    var lightDirection: SIMD3<Float>
    var lightAmbient: SIMD3<Float>
    var lightDiffuse: SIMD3<Float>
    var weatherLightColor: SIMD3<Float>
}

struct GroundFragmentUniforms {
    var lightMapUse: Int32

    var fogUse: Int32
    var fogNear: Float
    var fogFar: Float
    var fogColor: SIMD3<Float>
}

public final class GroundRenderer {
    public let device: any MTLDevice

    private let renderPipelineState: any MTLRenderPipelineState
    private let depthStencilState: (any MTLDepthStencilState)?

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        let library = try device.makeDefaultLibrary(bundle: .module)

        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "groundVertexShader")
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "groundFragmentShader")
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
    }

    public func render(
        resource: GroundRenderResource,
        fog: Fog,
        weatherLightColor: SIMD3<Float> = .one,
        modelMatrix: simd_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard let vertexBuffer = resource.vertexBuffer else {
            return
        }

        var vertexUniforms = GroundVertexUniforms(
            modelMatrix: modelMatrix,
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            lightDirection: resource.light.direction,
            lightAmbient: resource.light.ambient,
            lightDiffuse: resource.light.diffuse,
            weatherLightColor: weatherLightColor
        )

        var fragmentUniforms = GroundFragmentUniforms(
            lightMapUse: resource.lightmapTexture == nil ? 0 : 1,
            fogUse: fog.isEnabled ? 1 : 0,
            fogNear: fog.near,
            fogFar: fog.far,
            fogColor: fog.color
        )

        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthStencilState)

        renderCommandEncoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)
        renderCommandEncoder.setVertexBytes(
            &vertexUniforms,
            length: MemoryLayout<GroundVertexUniforms>.stride,
            index: 1
        )
        renderCommandEncoder.setFragmentBytes(
            &fragmentUniforms,
            length: MemoryLayout<GroundFragmentUniforms>.stride,
            index: 0
        )
        renderCommandEncoder.setFragmentTexture(resource.lightmapTexture, index: 1)

        for mesh in resource.meshes {
            renderCommandEncoder.setFragmentTexture(mesh.texture, index: 0)
            renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: mesh.vertexStart, vertexCount: mesh.vertexCount)
        }
    }
}
