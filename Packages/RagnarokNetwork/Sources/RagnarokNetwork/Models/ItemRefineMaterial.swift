//
//  ItemRefineMaterial.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/28.
//

import RagnarokPackets

public struct ItemRefineMaterial: Equatable, Hashable, Identifiable, Sendable {
    public let itemID: Int
    public let chance: Int
    public let zeny: Int

    public var id: Int {
        itemID
    }

    public init(itemID: Int, chance: Int, zeny: Int) {
        self.itemID = itemID
        self.chance = chance
        self.zeny = zeny
    }

    public init(from packet: PACKET_ZC_REFINING_MATERIAL_LIST_SUB) {
        self.itemID = Int(packet.itemId)
        self.chance = Int(packet.chance)
        self.zeny = Int(packet.zeny)
    }
}
