//
//  EffectRenderCollector.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/3.
//

import RagnarokRendering
import simd

struct EffectRenderCollector {
    var strPayloads: [STREffectRenderer.RenderPayload] = []
    var primitiveCollector: EffectPrimitiveBatchCollector

    init(fog: Fog = Fog(), modelMatrix: simd_float4x4 = matrix_identity_float4x4) {
        self.primitiveCollector = EffectPrimitiveBatchCollector(fog: fog, modelMatrix: modelMatrix)
    }

    mutating func append(_ payload: STREffectRenderer.RenderPayload) {
        strPayloads.append(payload)
    }

    mutating func append(contentsOf payloads: [STREffectRenderer.RenderPayload]) {
        strPayloads.append(contentsOf: payloads)
    }
}
