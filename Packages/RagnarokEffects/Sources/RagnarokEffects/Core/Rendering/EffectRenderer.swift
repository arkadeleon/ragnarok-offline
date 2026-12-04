//
//  EffectRenderer.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/3.
//

import Metal
import RagnarokRendering
import simd

public final class EffectRenderer {
    public struct RenderPayload {
        enum Storage {
            case str(STREffectRenderer.RenderPayload)
            case primitive(EffectPrimitiveBatchRenderer.RenderPayload)
        }

        let storage: Storage

        init(storage: Storage) {
            self.storage = storage
        }
    }

    public let device: any MTLDevice
    public let configuration: RenderConfiguration

    private let strRenderer: STREffectRenderer
    private let primitiveRenderer: EffectPrimitiveBatchRenderer

    public init(device: any MTLDevice, configuration: RenderConfiguration) throws {
        self.device = device
        self.configuration = configuration
        self.strRenderer = try STREffectRenderer(device: device, configuration: configuration)
        self.primitiveRenderer = try EffectPrimitiveBatchRenderer(device: device, configuration: configuration)
    }

    public func render(
        payload: RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        viewport: MTLViewport? = nil,
        camera: RenderCamera,
        renderCommandEncoder: any MTLRenderCommandEncoder
    ) {
        switch payload.storage {
        case .str(let strPayload):
            strRenderer.render(
                payload: strPayload,
                modelMatrix: modelMatrix,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        case .primitive(let primitivePayload):
            primitiveRenderer.render(
                payload: primitivePayload,
                modelMatrix: modelMatrix,
                viewport: viewport,
                camera: camera,
                renderCommandEncoder: renderCommandEncoder
            )
        }
    }
}

extension RenderQueue {
    public func submit(
        effect payload: EffectRenderer.RenderPayload,
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (EffectRenderer.RenderPayload) -> Payload
    ) {
        switch payload.storage {
        case .str(let strPayload):
            submit(strEffect: strPayload, modelMatrix: modelMatrix) {
                transform(EffectRenderer.RenderPayload(storage: .str($0)))
            }
        case .primitive(let primitivePayload):
            submit(effectPrimitive: primitivePayload, modelMatrix: modelMatrix) {
                transform(EffectRenderer.RenderPayload(storage: .primitive($0)))
            }
        }
    }

    public func submit(
        effects payloads: [EffectRenderer.RenderPayload],
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        transform: (EffectRenderer.RenderPayload) -> Payload
    ) {
        for payload in payloads {
            submit(effect: payload, modelMatrix: modelMatrix, transform: transform)
        }
    }
}
