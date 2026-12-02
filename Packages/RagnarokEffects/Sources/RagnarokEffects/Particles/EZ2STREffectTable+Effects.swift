//
//  EZ2STREffectTable+Effects.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/27.
//

import RagnarokConstants
import RagnarokResources

extension EZ2STREffectTable {
    public static let baseEffectID: Int = 10000

    public var effectIDs: [EffectID] {
        entries.map(\.effectID)
    }

    public func entry(for effectID: EffectID) -> EZ2STREffectTable.Entry? {
        let id = effectID.rawValue - Self.baseEffectID
        guard id >= 0 else {
            return nil
        }
        return entry(forID: id)
    }

    public func effectID(named name: String) -> EffectID? {
        entry(named: name)?.effectID
    }
}

extension EZ2STREffectTable.Entry {
    public var effectID: EffectID {
        EffectID(rawValue: EZ2STREffectTable.baseEffectID + id)
    }
}
