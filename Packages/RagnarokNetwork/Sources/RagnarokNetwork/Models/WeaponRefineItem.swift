//
//  WeaponRefineItem.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct WeaponRefineItem: Equatable, Hashable, Sendable {
    public let index: Int
    public let itemID: Int
    public let refine: Int
    public let slots: [Int]

    public init(
        index: Int = 0,
        itemID: Int = 0,
        refine: Int = 0,
        slots: [Int] = [0, 0, 0, 0]
    ) {
        self.index = index
        self.itemID = itemID
        self.refine = refine
        self.slots = slots
    }

    public init(from item: PACKET_ZC_NOTIFY_WEAPONITEMLIST_sub) {
        index = Int(item.index)
        itemID = Int(item.itemId)
        refine = Int(item.refine)
        slots = item.slot.card.map(Int.init)
    }
}
