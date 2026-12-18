//
//  EffectRenderContext.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/12/3.
//

import RagnarokRendering

@MainActor
struct EffectRenderContext {
    let fog: Fog
    let world: any EffectWorldContext
    let assets: EffectAssetStore?
    let usesEffects: Bool

    init(
        fog: Fog,
        world: any EffectWorldContext,
        assets: EffectAssetStore? = nil,
        usesEffects: Bool = true
    ) {
        self.fog = fog
        self.world = world
        self.assets = assets
        self.usesEffects = usesEffects
    }
}
