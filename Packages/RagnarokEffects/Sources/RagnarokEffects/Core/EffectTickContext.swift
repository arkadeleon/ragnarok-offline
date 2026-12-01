//
//  EffectTickContext.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation

struct EffectTickContext {
    let world: any EffectWorldContext
    let assets: EffectAssetStore?
    let currentTick: Int
    let usesMinimalEffects: Bool

    private let onSpawnChild: (EffectSpawnRequest) -> Void

    init(
        world: any EffectWorldContext,
        assets: EffectAssetStore?,
        currentTick: Int,
        usesMinimalEffects: Bool,
        onSpawnChild: @escaping (EffectSpawnRequest) -> Void
    ) {
        self.world = world
        self.assets = assets
        self.currentTick = currentTick
        self.usesMinimalEffects = usesMinimalEffects
        self.onSpawnChild = onSpawnChild
    }

    func spawnChildEffect(_ request: EffectSpawnRequest) {
        onSpawnChild(request)
    }
}
