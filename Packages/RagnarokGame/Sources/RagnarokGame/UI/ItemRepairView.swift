//
//  ItemRepairView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokNetwork
import SwiftUI

/// Lists damaged equipment available for repair (`PACKET_ZC_REPAIRITEMLIST`).
///
/// Triggered by:
/// - Blacksmith skill Weapon Repair (`BS_REPAIRWEAPON`)
struct ItemRepairView: View {
    var items: [RepairItem]

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: gameContext.messageStringTable.localizedMessageString(forID: 812),
            entries: items.map { item in
                let baseName = gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID) ?? "\(item.itemID)"
                let name = item.refine > 0 ? "+\(item.refine) \(baseName)" : baseName
                return ItemSelectionEntry(id: item.index, itemID: item.itemID, name: name)
            },
            onConfirm: { entry in
                if let item = items.first(where: { $0.index == entry.id }) {
                    playSession.repairItem(item)
                }
            },
            onCancel: {
                playSession.cancelItemRepair()
            }
        )
    }
}

#Preview {
    ItemRepairView(items: [
        RepairItem(index: 0, itemID: 1101),
        RepairItem(index: 1, itemID: 2101, refine: 4),
    ])
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}
