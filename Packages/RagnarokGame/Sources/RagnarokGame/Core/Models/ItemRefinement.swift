//
//  ItemRefinement.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/28.
//

import RagnarokNetwork
import RagnarokPackets

struct ItemRefinement: Equatable, Sendable {
    static let blacksmithBlessingItemID = 6635

    var selectedItemIndex: Int?
    var blacksmithBlessingCount = 0
    var materials: [ItemRefineMaterial] = []
    var isRequestPending = false

    mutating func reset() {
        selectedItemIndex = nil
        blacksmithBlessingCount = 0
        materials = []
        isRequestPending = false
    }

    mutating func beginRequest() {
        isRequestPending = true
    }

    @discardableResult
    mutating func update(from packet: PACKET_ZC_REFINING_MATERIAL_LIST) -> Bool {
        let index = Int(packet.itemIndex)
        let newMaterials = packet.req.map(ItemRefineMaterial.init(from:))
        isRequestPending = false

        guard index != -1, !newMaterials.isEmpty else {
            return false
        }

        selectedItemIndex = index
        blacksmithBlessingCount = Int(packet.blacksmithBlessing)
        materials = newMaterials
        return true
    }

    mutating func update(from packet: PACKET_ZC_ACK_ITEMREFINING) {
        if packet.result == 1 {
            reset()
        } else {
            isRequestPending = false
        }
    }
}
