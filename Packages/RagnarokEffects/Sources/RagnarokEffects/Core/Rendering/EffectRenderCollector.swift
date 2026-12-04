//
//  EffectRenderCollector.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/3.
//

import RagnarokRendering

struct EffectRenderCollector {
    var strPayloads: [STREffectRenderer.RenderPayload] = []
    var primitiveCollector: EffectPrimitiveBatchCollector

    var payloads: [EffectRenderer.RenderPayload] {
        var payloads: [EffectRenderer.RenderPayload] = []
        payloads.reserveCapacity(strPayloads.count + primitiveCollector.batches.count)
        for strPayload in strPayloads {
            payloads.append(EffectRenderer.RenderPayload(storage: .str(strPayload)))
        }
        for primitivePayload in primitiveCollector.batches {
            payloads.append(EffectRenderer.RenderPayload(storage: .primitive(primitivePayload)))
        }
        return payloads
    }

    init(fog: Fog) {
        self.primitiveCollector = EffectPrimitiveBatchCollector(fog: fog)
    }

    mutating func append(_ payload: STREffectRenderer.RenderPayload) {
        strPayloads.append(payload)
    }

    mutating func append(contentsOf payloads: [STREffectRenderer.RenderPayload]) {
        strPayloads.append(contentsOf: payloads)
    }
}
