//
//  ItemIdentifyView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/26.
//

import SwiftUI

/// Lists unidentified items in the inventory to appraise (`PACKET_ZC_ITEMIDENTIFY_LIST`).
///
/// Triggered by:
/// - Magnifier item
/// - Merchant skill Item Appraisal (`MC_IDENTIFY`)
struct ItemIdentifyView: View {
    var indices: [Int]

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: gameContext.messageStringTable.localizedMessageString(forID: 521),
            entries: indices.compactMap { index in
                guard let item = playSession.inventory.items[index] else {
                    return nil
                }
                let name = gameContext.itemInfoTable.localizedUnidentifiedItemName(forItemID: item.itemID) ?? "\(item.itemID)"
                return ItemSelectionEntry(id: index, itemID: item.itemID, name: name)
            },
            onConfirm: { entry in
                playSession.identifyItem(at: entry.id)
            },
            onCancel: {
                playSession.cancelItemIdentify()
            }
        )
    }
}

#Preview {
    ItemIdentifyView(indices: [2, 3])
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameSession.testing)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
