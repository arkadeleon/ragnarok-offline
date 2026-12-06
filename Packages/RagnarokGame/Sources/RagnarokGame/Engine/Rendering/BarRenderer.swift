//
//  BarRenderer.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/12.
//

import Metal
import RagnarokRendering
import simd

final class BarRenderer {
    struct RenderPayload {
        let vertices: [SpriteVertex]
        let worldPosition: SIMD3<Float>
    }

    let device: any MTLDevice

    private let renderPipelineState: any MTLRenderPipelineState
    private let depthStencilState: (any MTLDepthStencilState)?

    /// The bars are solid colors, so the sprite shader samples a single white pixel and
    /// takes the color from the vertices.
    private let whiteTexture: (any MTLTexture)?

    init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        let library = try device.makeDefaultLibrary(bundle: .module)

        let renderPipelineDescriptor = MTLRenderPipelineDescriptor()
        renderPipelineDescriptor.vertexFunction = library.makeFunction(name: "spriteVertexShader")
        renderPipelineDescriptor.fragmentFunction = library.makeFunction(name: "spriteFragmentShader")
        renderPipelineDescriptor.maxVertexAmplificationCount = configuration.amplificationCount
        renderPipelineDescriptor.colorAttachments[0].pixelFormat = configuration.colorPixelFormat
        renderPipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
        renderPipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .one
        renderPipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
        renderPipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        renderPipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        renderPipelineDescriptor.depthAttachmentPixelFormat = configuration.depthStencilPixelFormat
        renderPipelineState = try device.makeRenderPipelineState(descriptor: renderPipelineDescriptor)

        // Bars are always visible.
        let depthStencilDescriptor = MTLDepthStencilDescriptor()
        depthStencilDescriptor.depthCompareFunction = .always
        depthStencilDescriptor.isDepthWriteEnabled = false
        depthStencilState = device.makeDepthStencilState(descriptor: depthStencilDescriptor)

        let textureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: 1,
            height: 1,
            mipmapped: false
        )
        whiteTexture = device.makeTexture(descriptor: textureDescriptor)
        whiteTexture?.label = "bar-white"
        whiteTexture?.replace(
            region: MTLRegionMake2D(0, 0, 1, 1),
            mipmapLevel: 0,
            withBytes: [UInt8](repeating: .max, count: 4),
            bytesPerRow: 4
        )
    }

    func render(
        payload: RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard !payload.vertices.isEmpty, let whiteTexture else {
            return
        }

        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthStencilState)
        renderCommandEncoder.setFragmentTexture(whiteTexture, index: 0)

        var uniforms = SpriteVertexUniforms(
            modelMatrix: modelMatrix,
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            spriteWorldPosition: SIMD4<Float>(payload.worldPosition, 0),
            cameraPosition: SIMD4<Float>(camera.position, 0),
            viewport: .zero,
            groundLight: .one,
            fogUse: 0,
            fogNear: 0,
            fogFar: 0,
            fogColor: .zero,
            waterClipMode: 0,
            isDepthReversed: 0
        )

        payload.vertices.withUnsafeBytes { bytes in
            renderCommandEncoder.setVertexBytes(bytes.baseAddress!, length: bytes.count, index: 0)
        }
        renderCommandEncoder.setVertexBytes(
            &uniforms,
            length: MemoryLayout<SpriteVertexUniforms>.stride,
            index: 1
        )
        renderCommandEncoder.setFragmentBytes(
            &uniforms,
            length: MemoryLayout<SpriteVertexUniforms>.stride,
            index: 0
        )
        renderCommandEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: payload.vertices.count)
    }
}

extension RenderQueue {
    func submit(
        bar payload: BarRenderer.RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (BarRenderer.RenderPayload) -> Payload
    ) {
        guard !payload.vertices.isEmpty else {
            return
        }

        submit(
            bucket: .overlay,
            modelMatrix: modelMatrix,
            payload: transform(payload)
        )
    }

    func submit(
        bars payloads: [BarRenderer.RenderPayload],
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (BarRenderer.RenderPayload) -> Payload
    ) {
        for payload in payloads {
            submit(bar: payload, modelMatrix: modelMatrix, transform: transform)
        }
    }
}
