//
//  ShowEffect.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import Foundation
import RagnarokConstants

/// Container effect tracking tagged child effects attached to an actor (`EF_SHOW_EFFECT` / 2375).
final class ShowEffect: ParticleEffect {
    private(set) var taggedEffects: [Int : EffectID] = [:]

    var count: Int {
        taggedEffects.count
    }

    func add(tag: Int, effectID: EffectID, context: EffectTickContext) {
        guard taggedEffects[tag] == nil else {
            return
        }
        let childRequest = EffectSpawnRequest(
            effectID: effectID,
            worldPosition: EffectSpace.toWorldPosition(position),
            ownerObjectID: ownerObjectID,
            targetObjectID: targetObjectID,
            attachmentKey: .status(tag)
        )
        context.spawnChildEffect(childRequest)
        taggedEffects[tag] = effectID
    }

    func remove(tag: Int) {
        taggedEffects.removeValue(forKey: tag)
    }

    override func close() {
        taggedEffects.removeAll()
    }
}
