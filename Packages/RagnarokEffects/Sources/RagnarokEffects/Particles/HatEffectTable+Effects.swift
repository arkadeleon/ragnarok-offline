//
//  HatEffectTable+Effects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import RagnarokConstants
import RagnarokScript

extension HatEffectTable {
    public var effectIDs: [EffectID] {
        entries.map(\.effectID)
    }

    public func entry(for effectID: EffectID) -> HatEffectTable.Entry? {
        let hatEffectID = effectID.rawValue - EffectID.ef_hat_effect_base.rawValue
        guard hatEffectID >= 0 else {
            return nil
        }
        return entry(forHatEffectID: hatEffectID)
    }
}

extension HatEffectTable.Entry {
    public var effectID: EffectID {
        EffectID(rawValue: EffectID.ef_hat_effect_base.rawValue + hatEffectID)
    }

    var definition: EZ2STRScreenEffectDefinition {
        EZ2STRScreenEffectDefinition(
            effectID: effectID,
            strPath: resourceName,
            isLooping: true,
            isRetained: true,
            isAttachedToHead: isAttachedToHead,
            isHeadEffect: true,
            headOffsetX: effectiveOffsetX(resourceName: resourceName, scriptOffsetX: Float(offsetX)),
            headOffsetYDelta: Float(offsetY),
            ignoresRidingHeight: ignoresRidingHeight,
            adjustsSizeWhenShrinkState: adjustsSizeWhenShrinkState,
            adjustsPositionWhenShrinkState: adjustsPositionWhenShrinkState
        )
    }

    private func effectiveOffsetX(resourceName: String, scriptOffsetX: Float) -> Float {
        var baseOffset: Float = 0
        if resourceName.contains("strangelights") || resourceName.contains("superstar") {
            baseOffset = 5
        } else if resourceName.contains("ljosalfar") {
            baseOffset = 8
        }
        return baseOffset + scriptOffsetX
    }
}
