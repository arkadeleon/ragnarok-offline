//
//  ItemMakingView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokNetwork
import SwiftUI

/// Lists craftable items returned by the server for crafting skills and tools.
///
/// Shown on:
/// - `PACKET_ZC_MAKINGARROW_LIST`: Archer Arrow Crafting (`AC_MAKINGARROW`).
/// - `PACKET_ZC_MAKINGITEM_LIST`: Cooking Kits, Genetic Mixed Cooking (`GN_MIX_COOKING`),
///   Create Bomb (`GN_MAKEBOMB`), Special Pharmacy (`GN_S_PHARMACY`),
///   Meister Manufacture Machine (`MT_M_MACHINE`), and Biolo Bionic Pharmacy (`BO_BIONIC_PHARMACY`).
/// - `PACKET_ZC_MAKABLEITEMLIST`: Blacksmith smelting/forging (Furnaces and Hammers),
///   Alchemist Prepare Potion (`AM_PHARMACY`), Rune Knight Rune Mastery (`RK_RUNEMASTERY`),
///   and Guillotine Cross Create New Poison (`GC_CREATENEWPOISON`).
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
