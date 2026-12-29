//
//  RepairItem.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokPackets

public struct RepairItem: Equatable, Hashable, Sendable {
    public let index: Int
    public let itemID: Int
    public let slots: [Int]
    public let refine: Int
    public let grade: Int

    public init(
        index: Int = 0,
        itemID: Int = 0,
        slots: [Int] = [0, 0, 0, 0],
        refine: Int = 0,
        grade: Int = 0
    ) {
        self.index = index
        self.itemID = itemID
        self.slots = slots
        self.refine = refine
        self.grade = grade
    }

    public init(from item: REPAIRITEM_INFO2) {
        index = Int(item.index)
        itemID = Int(item.itemId)
        slots = item.slot.card.map(Int.init)
        refine = Int(item.refine)
        grade = Int(item.grade)
    }
}

extension REPAIRITEM_INFO2 {
    public init(from item: RepairItem) {
        self.init()

        index = Int16(item.index)
        itemId = UInt32(item.itemID)
        slot.card = item.slots.map(UInt32.init)
        refine = UInt8(item.refine)
        grade = UInt8(item.grade)
    }
}
