//
//  CombatTextRenderer.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/7/15.
//

import Metal
import RagnarokRendering
import RagnarokShaders
import simd

final class CombatTextRenderer {
    struct RenderPayload {
        let vertices: [SpriteVertex]
        let worldPosition: SIMD3<Float>
        let texture: any MTLTexture
    }

    let device: any MTLDevice

    private let renderPipelineState: any MTLRenderPipelineState
    private let depthStencilState: (any MTLDepthStencilState)?

    init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device

        let library = RagnarokShadersLibrary(device)!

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

        // Combat text is always visible.
        let depthStencilDescriptor = MTLDepthStencilDescriptor()
        depthStencilDescriptor.depthCompareFunction = .always
        depthStencilDescriptor.isDepthWriteEnabled = false
        depthStencilState = device.makeDepthStencilState(descriptor: depthStencilDescriptor)
    }

    func render(
        payload: RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        guard !payload.vertices.isEmpty else {
            return
        }

        renderCommandEncoder.setRenderPipelineState(renderPipelineState)
        renderCommandEncoder.setDepthStencilState(depthStencilState)
        renderCommandEncoder.setFragmentTexture(payload.texture, index: 0)

        var uniforms = SpriteVertexUniforms(
            modelMatrix: modelMatrix,
            viewMatrix: camera.viewMatrix,
            projectionMatrix: camera.projectionMatrix,
            spriteWorldPosition: SIMD4<Float>(payload.worldPosition, 0),
            cameraPosition: SIMD4<Float>(camera.position, 0),
            viewport: .zero,
            shadow: 1,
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
        combatText payload: CombatTextRenderer.RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (CombatTextRenderer.RenderPayload) -> Payload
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
        combatTexts payloads: [CombatTextRenderer.RenderPayload],
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (CombatTextRenderer.RenderPayload) -> Payload
    ) {
        for payload in payloads {
            submit(combatText: payload, modelMatrix: modelMatrix, transform: transform)
        }
    }
}
