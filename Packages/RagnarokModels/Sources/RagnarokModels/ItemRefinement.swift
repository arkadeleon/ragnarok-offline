//
//  ItemRefinement.swift
//  RagnarokModels
//
//  Created by Leon Li on 2026/12/28.
//

import RagnarokPackets

public struct ItemRefinementMaterial: Equatable, Hashable, Identifiable, Sendable {
    public var itemID: Int
    public var chance: Int
    public var zeny: Int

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

public struct ItemRefinement: Equatable, Sendable {
    public static let blacksmithBlessingItemID = 6635

    public var selectedItemIndex: Int?
    public var blacksmithBlessingCount = 0
    public var materials: [ItemRefinementMaterial] = []
    public var isRequestPending = false

    public init() {
    }

    public mutating func reset() {
        selectedItemIndex = nil
        blacksmithBlessingCount = 0
        materials = []
        isRequestPending = false
    }

    public mutating func beginRequest() {
        isRequestPending = true
    }

    @discardableResult
    public mutating func update(from packet: PACKET_ZC_REFINING_MATERIAL_LIST) -> Bool {
        let index = Int(packet.itemIndex)
        let newMaterials = packet.req.map(ItemRefinementMaterial.init(from:))
        isRequestPending = false

        guard index != -1, !newMaterials.isEmpty else {
            return false
        }

        selectedItemIndex = index
        blacksmithBlessingCount = Int(packet.blacksmithBlessing)
        materials = newMaterials
        return true
    }

    public mutating func update(from packet: PACKET_ZC_ACK_ITEMREFINING) {
        if packet.result == 1 {
            reset()
        } else {
            isRequestPending = false
        }
    }
}
