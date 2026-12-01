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

    var srcBlend: EffectBlendFactor
    var dstBlend: EffectBlendFactor
    var depthTest: Bool
    var depthWrite: Bool
    var cullMode: MTLCullMode
    var bucket: RenderPassBucket
    var depthBias: Float
    var alphaTestThreshold: Float

    var isAdditive: Bool {
        dstBlend.isAdditiveDestination
    }

    init(
        srcBlend: EffectBlendFactor = .sourceAlpha,
        dstBlend: EffectBlendFactor = .oneMinusSourceAlpha,
        depthTest: Bool = true,
        depthWrite: Bool = false,
        cullMode: MTLCullMode = .none,
        bucket: RenderPassBucket = .translucent,
        depthBias: Float = 0,
        alphaTestThreshold: Float = 0.001
    ) {
        self.srcBlend = srcBlend
        self.dstBlend = dstBlend
        self.depthTest = depthTest
        self.depthWrite = depthWrite
        self.cullMode = cullMode
        self.bucket = bucket
        self.depthBias = depthBias
        self.alphaTestThreshold = alphaTestThreshold
    }
}
