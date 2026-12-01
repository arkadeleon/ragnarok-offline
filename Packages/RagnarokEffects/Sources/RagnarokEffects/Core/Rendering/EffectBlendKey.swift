//
//  EffectBlendKey.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/24.
//

struct EffectBlendKey: Hashable, Sendable {
    let srcBlend: EffectBlendFactor
    let dstBlend: EffectBlendFactor

    var isAdditive: Bool {
        dstBlend.isAdditiveDestination
    }
}

extension EffectBlendKey {
    init(d3dSourceBlend: Int32, d3dDestinationBlend: Int32) {
        self.srcBlend = EffectBlendFactor(d3dBlend: d3dSourceBlend)
        self.dstBlend = EffectBlendFactor(d3dBlend: d3dDestinationBlend)
    }
}
