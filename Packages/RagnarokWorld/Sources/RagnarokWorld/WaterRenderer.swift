//
//  WaterRenderer.swift
//  RagnarokWorld
//
//  Created by Leon Li on 2020/7/15.
//

import Foundation
import Metal
import RagnarokRendering
import simd

struct WaterVertexUniforms {
    var modelMatrix: simd_float4x4
    var viewMatrix: simd_float4x4
    var projectionMatrix: simd_float4x4

    var waveHeight: Float
    var wavePitch: Float
    var waterOffset: Float
}

struct WaterFragmentUniforms {
    var lightAmbient: SIMD3<Float>
    var lightDiffuse: SIMD3<Float>
    var lightOpacity: Float

    var opacity: Float

    var fogUse: Int32
    var fogNear: Float
    var fogFar: Float
    var fogColor: SIMD3<Float>
}

public final class WaterRenderer {
    public let device: any MTLDevice

    private let renderPipelineState: any MTLRenderPipelineState
    private let depthStencilState: (any MTLDepthStencilState)?
    private let depthRenderPipelineState: any MTLRenderPipelineState
    private let depthWriteStencilState: (any MTLDepthStencilState)?

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        let library = try device.makeDefaultLibrary(bundle: .module)

        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "waterVertexShader")
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "waterFragmentShader")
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
        depthStencilDescriptor.isDepthWriteEnabled = false
        depthStencilState = device.makeDepthStencilState(descriptor: depthStencilDescriptor)

        let depthPipelineDescriptor = MTLRenderPipelineDescriptor()
        depthPipelineDescriptor.vertexFunction = library.makeFunction(name: "waterVertexShader")
        depthPipelineDescriptor.fragmentFunction = nil
        depthPipelineDescriptor.maxVertexAmplificationCount = configuration.amplificationCount
        depthPipelineDescriptor.colorAttachments[0].pixelFormat = .invalid
        depthPipelineDescriptor.depthAttachmentPixelFormat = configuration.depthStencilPixelFormat
        depthRenderPipelineState = try device.makeRenderPipelineState(descriptor: depthPipelineDescriptor)

        let depthWriteDescriptor = MTLDepthStencilDescriptor()
        depthWriteDescriptor.depthCompareFunction = configuration.depthCompareFunction
        depthWriteDescriptor.isDepthWriteEnabled = true
        depthWriteStencilState = device.makeDepthStencilState(descriptor: depthWriteDescriptor)
    }

    public func renderDepth(
        resource: WaterRenderResource,
        modelMatrix: simd_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard resource.vertexCount > 0 else {
            return
        }

        var vertexUniforms = makeVertexUniforms(
            resource: resource,
            modelMatrix: modelMatrix,
            camera: camera
        )

        renderCommandEncoder.setRenderPipelineState(depthRenderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthWriteStencilState)
        renderCommandEncoder.setVertexBuffer(resource.vertexBuffer, offset: 0, index: 0)
        renderCommandEncoder.setVertexBytes(
            &vertexUniforms,
            length: MemoryLayout<WaterVertexUniforms>.stride,
            index: 1
        )
        renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: resource.vertexCount)
    }

    public func render(
        resource: WaterRenderResource,
        fog: Fog,
        modelMatrix: simd_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard resource.vertexCount > 0, let texture = resource.currentTexture else {
            return
        }

        var vertexUniforms = makeVertexUniforms(
            resource: resource,
            modelMatrix: modelMatrix,
            camera: camera
        )

        var fragmentUniforms = WaterFragmentUniforms(
            lightAmbient: resource.light.ambient,
            lightDiffuse: resource.light.diffuse,
            lightOpacity: resource.light.opacity,
            opacity: resource.waterOpacity,
            fogUse: fog.isEnabled ? 1 : 0,
            fogNear: fog.near,
            fogFar: fog.far,
            fogColor: fog.color
        )

        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthStencilState)

        renderCommandEncoder.setVertexBuffer(resource.vertexBuffer, offset: 0, index: 0)
        renderCommandEncoder.setVertexBytes(
            &vertexUniforms,
            length: MemoryLayout<WaterVertexUniforms>.stride,
            index: 1
        )
        renderCommandEncoder.setFragmentBytes(
            &fragmentUniforms,
            length: MemoryLayout<WaterFragmentUniforms>.stride,
            index: 0
        )
        renderCommandEncoder.setFragmentTexture(texture, index: 0)
        renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: resource.vertexCount)
    }

    private func makeVertexUniforms(
        resource: WaterRenderResource,
        modelMatrix: simd_float4x4,
        camera: RenderCamera
    ) -> WaterVertexUniforms {
        WaterVertexUniforms(
            modelMatrix: modelMatrix,
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            waveHeight: resource.waveHeight,
            wavePitch: resource.wavePitch,
            waterOffset: resource.waterOffset
        )
    }
}
