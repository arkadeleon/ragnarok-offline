//
//  ItemMakingView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokModels
import SwiftUI

struct ItemMakingView: View {
    var list: ItemMakingList

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: title,
            entries: list.itemIDs.enumerated().map { index, itemID in
                let name = gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
                return ItemSelectionEntry(id: index, itemID: itemID, name: name)
            },
            onConfirm: { entry in
                playSession.makeItem(itemID: entry.itemID)
            },
            onCancel: {
                playSession.cancelItemMaking()
            }
        )
    }

    private var title: String {
        switch list.kind {
        case .arrow, .item:
            "LIST"
        case .makable:
            gameContext.messageStringTable.localizedMessageString(forID: 425)
        }
    }
}

#Preview {
    ItemMakingView(list: ItemMakingList(kind: .arrow, itemIDs: [1750, 1751, 1752]))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
