//
//  ItemRefinementView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/28.
//

import RagnarokNetwork
import SwiftUI

/// Equipment selection UI for NPC item refinement (`PACKET_ZC_OPEN_REFINING_UI`).
///
/// Triggered by:
/// - Refining NPCs (`refineui` script command)
struct ItemRefinementView: View {
    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: gameContext.messageStringTable[2966],
            entries: refinableItems.map { item in
                let baseName = gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID) ?? "\(item.itemID)"
                let name = item.refine > 0 ? "+\(item.refine) \(baseName)" : baseName
                return ItemSelectionEntry(id: item.index, itemID: item.itemID, name: name)
            },
            onConfirm: { entry in
                playSession.selectItemForRefinement(at: entry.id)
            },
            onCancel: {
                playSession.closeItemRefinement()
            }
        )
    }

    private var refinableItems: [InventoryItem] {
        playSession.inventory.equipItems.filter {
            $0.isIdentified && !$0.isDamaged && $0.type != .ammo && $0.type != .petegg && $0.type != .petarmor
        }
    }
}

#Preview {
    ItemRefinementView()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
