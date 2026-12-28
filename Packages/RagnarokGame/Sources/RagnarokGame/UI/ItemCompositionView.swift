//
//  ItemCompositionView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/26.
//

import SwiftUI

/// Lists eligible equipment to compound a card into (`PACKET_ZC_ITEMCOMPOSITION_LIST`).
///
/// Triggered by:
/// - Using a card in the inventory (`PACKET_CZ_REQ_ITEMCOMPOSITION_LIST`)
struct ItemCompositionView: View {
    var cardIndex: Int
    var equipIndices: [Int]

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: gameContext.messageStringTable.localizedMessageString(forID: 522),
            entries: equipIndices.compactMap { index in
                guard let item = playSession.inventory.items[index] else {
                    return nil
                }
                let baseName = gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID) ?? "\(item.itemID)"
                let name = item.refine > 0 ? "+\(item.refine) \(baseName)" : baseName
                return ItemSelectionEntry(id: index, itemID: item.itemID, name: name)
            },
            onConfirm: { entry in
                playSession.composeItem(cardIndex: cardIndex, equipIndex: entry.id)
            },
            onCancel: {
                playSession.cancelItemComposition()
            }
        )
    }
}

#Preview {
    ItemCompositionView(cardIndex: 2, equipIndices: [3, 4])
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
