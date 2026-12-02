//
//  EffectViewerEffect.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/6/29.
//

import RagnarokConstants
import RagnarokEffects
import RagnarokResources
import RagnarokScript

struct EffectViewerEffect: Identifiable, Hashable {
    static var all: [EffectViewerEffect] {
        all(ez2strEffectTable: nil, hatEffectTable: nil)
    }

    static func all(
        ez2strEffectTable: EZ2STREffectTable?,
        hatEffectTable: HatEffectTable?
    ) -> [EffectViewerEffect] {
        var effectsByID: [EffectID : EffectViewerEffect] = [:]

        for effectID in EffectManager.builtInEffectIDs {
            effectsByID[effectID] = EffectViewerEffect(effectID: effectID)
        }
        if let hatEffectTable {
            for entry in hatEffectTable.entries {
                effectsByID[entry.effectID] = EffectViewerEffect(
                    effectID: entry.effectID,
                    customName: entry.displayName
                )
            }
        }
        if let ez2strEffectTable {
            for entry in ez2strEffectTable.entries {
                effectsByID[entry.effectID] = EffectViewerEffect(
                    effectID: entry.effectID,
                    customName: entry.displayName
                )
            }
        }

        return effectsByID.values.sorted { $0.effectID < $1.effectID }
    }

    var effectID: EffectID
    var customName: String?

    var id: EffectID {
        effectID
    }

    var displayName: String {
        if let customName {
            "#\(effectID.rawValue) \(customName)"
        } else if let name = effectID.name {
            "#\(effectID.rawValue) \(name.uppercased())"
        } else {
            "#\(effectID.rawValue) BSON_\(effectID.rawValue)"
        }
    }

    init(effectID: EffectID, customName: String? = nil) {
        self.effectID = effectID
        self.customName = customName
    }
}
