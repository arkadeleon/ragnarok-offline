//
//  EffectRenderContext.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/3.
//

import RagnarokRendering
import simd

@MainActor
struct EffectRenderContext {
    let fog: Fog
    let modelMatrix: simd_float4x4
    let world: any EffectWorldContext
    let assets: EffectAssetStore?

    init(
        fog: Fog = Fog(),
        modelMatrix: simd_float4x4 = matrix_identity_float4x4,
        world: any EffectWorldContext,
        assets: EffectAssetStore? = nil
    ) {
        self.fog = fog
        self.modelMatrix = modelMatrix
        self.world = world
        self.assets = assets
    }
}
