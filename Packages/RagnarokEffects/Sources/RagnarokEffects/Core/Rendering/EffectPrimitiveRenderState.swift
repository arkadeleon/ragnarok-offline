//
//  EffectPrimitiveRenderState.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/24.
//

import Metal
import RagnarokRendering

enum EffectPrimitiveRenderMode: Int32, Hashable, Sendable {
    case world3D = 0
    case billboard3D = 1
    case screen2D = 2
    case screen2DAbsolute = 3
}

struct EffectPrimitiveRenderState: Hashable, Sendable {
    static let alpha = EffectPrimitiveRenderState()
    static let additive = EffectPrimitiveRenderState(srcBlend: .sourceAlpha, dstBlend: .one)
    static let pureAdditive = EffectPrimitiveRenderState(srcBlend: .one, dstBlend: .one)
    static let inverseMask = EffectPrimitiveRenderState(srcBlend: .zero, dstBlend: .oneMinusSourceColor)

    var srcBlend: EffectBlendFactor = .sourceAlpha
    var dstBlend: EffectBlendFactor = .oneMinusSourceAlpha
    var depthTest: Bool = true
    var depthWrite: Bool = false
    var cullMode: MTLCullMode = .none
    var bucket: RenderPassBucket = .translucent
    var depthBias: Float = 0
    var alphaTestThreshold: Float = 0.001

    var isAdditive: Bool {
        dstBlend.isAdditiveDestination
    }
}
