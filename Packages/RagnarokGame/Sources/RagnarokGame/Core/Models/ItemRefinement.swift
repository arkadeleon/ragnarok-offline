//
//  ItemRefinement.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/28.
//

import Observation
import RagnarokNetwork
import RagnarokPackets

@MainActor
@Observable
final class ItemRefinement {
    static let blacksmithBlessingItemID = 6635

    var item: InventoryItem
    var blacksmithBlessingCount: Int
    var materials: [ItemRefineMaterial]
    var isRequestPending = false

    init?(from packet: PACKET_ZC_REFINING_MATERIAL_LIST, item: InventoryItem) {
        let index = Int(packet.itemIndex)
        let materials = packet.req.map(ItemRefineMaterial.init(from:))
        guard index == item.index, !materials.isEmpty else {
            return nil
        }

        self.item = item
        self.blacksmithBlessingCount = Int(packet.blacksmithBlessing)
        self.materials = materials
    }

    func beginRequest() {
        isRequestPending = true
    }

    func update(from packet: PACKET_ZC_ACK_ITEMREFINING) {
        item.refine = Int(packet.value)
        isRequestPending = false
    }
}
