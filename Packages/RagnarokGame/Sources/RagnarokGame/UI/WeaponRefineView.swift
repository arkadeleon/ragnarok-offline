//
//  WeaponRefineView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/26.
//

import RagnarokNetwork
import SwiftUI

/// Lists weapons eligible for skill-based refinement (`PACKET_ZC_NOTIFY_WEAPONITEMLIST`).
///
/// Triggered by:
/// - Whitesmith skill Upgrade Weapon (`WS_WEAPONREFINE`)
struct WeaponRefineView: View {
    var items: [WeaponRefineItem]

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        ItemSelectionListView(
            title: gameContext.messageStringTable.localizedMessageString(forID: 910),
            entries: items.map { item in
                let baseName = gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID) ?? "\(item.itemID)"
                let name = item.refine > 0 ? "+\(item.refine) \(baseName)" : baseName
                return ItemSelectionEntry(id: item.index, itemID: item.itemID, name: name)
            },
            onConfirm: { entry in
                playSession.refineWeapon(at: entry.id)
            },
            onCancel: {
                playSession.cancelWeaponRefine()
            }
        )
    }
}

#Preview {
    WeaponRefineView(items: [
        WeaponRefineItem(index: 2, itemID: 1101),
        WeaponRefineItem(index: 3, itemID: 1104, refine: 4),
    ])
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .environment(GameContext.testing)
    .environment(PlaySession.testing)
}
