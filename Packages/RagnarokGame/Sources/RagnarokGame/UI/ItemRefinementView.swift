//
//  ItemRefinementView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/28.
//

import RagnarokModels
import RagnarokResources
import SwiftUI

/// Two-step UI for NPC item refinement (`PACKET_ZC_OPEN_REFINING_UI` and `PACKET_ZC_REFINING_MATERIAL_LIST`).
///
/// Triggered by:
/// - Refining NPCs (`refineui` script command)
struct ItemRefinementView: View {
    var refinement: ItemRefinement

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    var body: some View {
        if let selectedItem {
            ItemRefinementProcessView(item: selectedItem, refinement: refinement)
        } else {
            ItemSelectionListView(
                title: title,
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
    }

    private var title: String {
        gameContext.messageStringTable.localizedMessageString(forID: 2966)
    }

    private var refinableItems: [InventoryItem] {
        playSession.inventory.equipItems.filter {
            $0.isIdentified && !$0.isDamaged && $0.type != .ammo && $0.type != .petegg && $0.type != .petarmor
        }
    }

    private var selectedItem: InventoryItem? {
        guard let index = refinement.selectedItemIndex else {
            return nil
        }
        return playSession.inventory.items[index]
    }
}

private struct ItemRefinementProcessView: View {
    var item: InventoryItem
    var refinement: ItemRefinement

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    @State private var selectedMaterialID: Int?
    @State private var useBlacksmithBlessing = false

    var body: some View {
        GameWindow {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    ItemRefinementIconView(itemID: item.itemID)

                    Text(itemDisplayName)
                        .font(.game(weight: .bold))
                        .foregroundStyle(Color.gameLabel)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    Button {
                        playSession.resetItemRefinement()
                    } label: {
                        Text("change", bundle: #bundle)
                            .padding(.horizontal, 6)
                    }
                    .buttonStyle(.game)
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(height: 20)
                    .disabled(refinement.isRequestPending)
                }

                VStack(spacing: 0) {
                    ForEach(refinement.materials) { material in
                        let ownedAmount = ownedAmount(forItemID: material.itemID)
                        let isSelected = selectedMaterialID == material.itemID
                        ItemRefinementMaterialRow(material: material, ownedAmount: ownedAmount, isSelected: isSelected)
                            .contentShape(Rectangle())
                            .opacity(ownedAmount > 0 ? 1 : 0.45)
                            .onTapGesture {
                                if ownedAmount > 0 {
                                    selectedMaterialID = material.itemID
                                }
                            }
                    }
                }
                .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))

                if refinement.blacksmithBlessingCount > 0 {
                    let blessingOwned = ownedAmount(forItemID: ItemRefinement.blacksmithBlessingItemID)
                    let blessingAvailable = blessingOwned >= refinement.blacksmithBlessingCount

                    Button {
                        useBlacksmithBlessing.toggle()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: useBlacksmithBlessing ? "checkmark.square.fill" : "square")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.gameLabel)

                            ItemRefinementIconView(itemID: ItemRefinement.blacksmithBlessingItemID)

                            Text(itemName(forItemID: ItemRefinement.blacksmithBlessingItemID))
                                .font(.game())
                                .foregroundStyle(Color.gameLabel)
                                .lineLimit(1)

                            Spacer(minLength: 4)

                            Text(verbatim: "\(blessingOwned)/\(refinement.blacksmithBlessingCount)")
                                .font(.game())
                                .foregroundStyle(Color.gameLabel)
                        }
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
                    }
                    .buttonStyle(.plain)
                    .opacity(blessingAvailable ? 1 : 0.45)
                    .disabled(!blessingAvailable || refinement.isRequestPending)
                }
            }
            .padding(8)
        } bottomBar: {
            GameBottomBar {
                // btn_ok.bmp
                Button {
                    guard let material = selectedMaterial else {
                        return
                    }
                    playSession.refineItem(
                        at: item.index,
                        materialItemID: material.itemID,
                        useBlacksmithBlessing: useBlacksmithBlessing
                    )
                } label: {
                    Text("OK", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
                .disabled(!canRefine)

                // btn_cancel.bmp
                Button {
                    playSession.closeItemRefinement()
                } label: {
                    Text("cancel", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
                .disabled(refinement.isRequestPending)
            }
        }
        .gameWindowTitle(Text(title))
        .gameWindowCloseAction {
            playSession.closeItemRefinement()
        }
        .frame(width: 280)
        .onAppear {
            syncMaterialSelection()
        }
        .onChange(of: refinement.materials) {
            syncMaterialSelection()
        }
        .onChange(of: refinement.blacksmithBlessingCount) {
            if refinement.blacksmithBlessingCount == 0 ||
                ownedAmount(forItemID: ItemRefinement.blacksmithBlessingItemID) < refinement.blacksmithBlessingCount {
                useBlacksmithBlessing = false
            }
        }
    }

    private var title: String {
        gameContext.messageStringTable.localizedMessageString(forID: 2966)
    }

    private var itemDisplayName: String {
        let name = itemName(forItemID: item.itemID)
        return item.refine > 0 ? "+\(item.refine) \(name)" : name
    }

    private var selectedMaterial: ItemRefinementMaterial? {
        refinement.materials.first {
            $0.itemID == selectedMaterialID
        }
    }

    private var canRefine: Bool {
        guard !refinement.isRequestPending, let material = selectedMaterial else {
            return false
        }
        guard ownedAmount(forItemID: material.itemID) > 0, playSession.playerStatus.zeny >= material.zeny else {
            return false
        }
        if useBlacksmithBlessing {
            return ownedAmount(forItemID: ItemRefinement.blacksmithBlessingItemID) >= refinement.blacksmithBlessingCount
        }
        return true
    }

    private func syncMaterialSelection() {
        if let currentID = selectedMaterialID,
           refinement.materials.contains(where: { $0.itemID == currentID }),
           ownedAmount(forItemID: currentID) > 0 {
            return
        }

        selectedMaterialID = refinement.materials.first {
            ownedAmount(forItemID: $0.itemID) > 0
        }?.itemID
    }

    private func ownedAmount(forItemID itemID: Int) -> Int {
        playSession.inventory.items.values
            .filter {
                $0.itemID == itemID
            }
            .reduce(0) {
                $0 + $1.amount
            }
    }

    private func itemName(forItemID itemID: Int) -> String {
        gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
    }
}

private struct ItemRefinementMaterialRow: View {
    var material: ItemRefinementMaterial
    var ownedAmount: Int
    var isSelected: Bool

    @Environment(GameContext.self) private var gameContext

    var body: some View {
        HStack(spacing: 6) {
            ItemRefinementIconView(itemID: material.itemID)

            VStack(alignment: .leading, spacing: 1) {
                Text(itemName)
                    .font(.game())
                    .foregroundStyle(Color.gameLabel)
                    .lineLimit(1)

                Text(verbatim: "×\(ownedAmount)")
                    .font(.game(size: 10))
                    .foregroundStyle(Color.gameLabel.opacity(0.75))
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 1) {
                Text(verbatim: "\(material.chance)%")
                    .font(.game())
                    .foregroundStyle(Color.gameLabel)

                Text(verbatim: "\(material.zeny) Z")
                    .font(.game(size: 10))
                    .foregroundStyle(Color.gameLabel.opacity(0.75))
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 3)
        .background(isSelected ? Color(#colorLiteral(red: 0.8039215686, green: 0.8784313725, blue: 1, alpha: 1)) : .clear)
    }

    private var itemName: String {
        gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: material.itemID) ?? "\(material.itemID)"
    }
}

private struct ItemRefinementIconView: View {
    var itemID: Int

    @Environment(GameContext.self) private var gameContext

    @State private var iconImage: Resources.Image?

    var body: some View {
        ZStack {
            if let iconImage {
                Image(decorative: iconImage.cgImage, scale: 1)
            }
        }
        .frame(width: 24, height: 24)
        .task(id: itemID) {
            iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: itemID)
        }
    }
}

#Preview {
    ItemRefinementView(refinement: ItemRefinement())
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
