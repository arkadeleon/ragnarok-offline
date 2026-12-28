//
//  ItemMakingProcessView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokConstants
import RagnarokResources
import SwiftUI

/// Secondary confirmation window for items selected from `PACKET_ZC_MAKABLEITEMLIST`.
///
/// Displays required materials from `MetalProcessItemList`, and 3 optional forge material slots
/// (Star Crumb and elemental stones) for Blacksmith weapon forging.
///
/// Triggered by:
/// - Blacksmith smelting/forging (Furnaces and Hammers)
/// - Alchemist skill Prepare Potion (`AM_PHARMACY`)
/// - Guillotine Cross skill Create New Poison (`GC_CREATENEWPOISON`)
/// - Skipped for Rune Knight and Dragon Knight (`RK_RUNEMASTERY`)
struct ItemMakingProcessView: View {
    var itemID: Int

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    @State private var selectedMaterials: [Int] = []

    private let forgeMaterialItemIDs = [1000, 994, 995, 996, 997]
    private let elementalStoneItemIDs: Set<Int> = [994, 995, 996, 997]
    private let nonMaterialTargetItemIDs: Set<Int> = [994, 995, 996, 997, 998, 999, 1000]

    var body: some View {
        GameWindow {
            VStack(alignment: .leading, spacing: 8) {
                Text(headerTitle)
                    .font(.game())
                    .foregroundStyle(Color.gameLabel)

                if !requiredMaterials.isEmpty {
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(Array(requiredMaterials.enumerated()), id: \.offset) { _, material in
                            Text(material)
                                .font(.game())
                                .foregroundStyle(Color.gameLabel)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(6)
                    .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
                }

                if acceptsMaterials {
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { index in
                            let materialID = index < selectedMaterials.count ? selectedMaterials[index] : nil
                            ForgeMaterialSlotView(itemID: materialID)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if index < selectedMaterials.count {
                                        selectedMaterials.remove(at: index)
                                    }
                                }
                        }
                    }

                    if !availableMaterials.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(availableMaterials, id: \.itemID) { material in
                                let isDisabled = !canAddMaterial(itemID: material.itemID, remainingCount: material.remainingCount)
                                Button {
                                    selectedMaterials.append(material.itemID)
                                } label: {
                                    ForgeMaterialPickerItemView(
                                        itemID: material.itemID,
                                        remainingCount: material.remainingCount
                                    )
                                }
                                .buttonStyle(.plain)
                                .opacity(isDisabled ? 0.4 : 1)
                                .disabled(isDisabled)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(8)
        } bottomBar: {
            GameBottomBar {
                // btn_ok.bmp
                Button {
                    playSession.confirmItemMakingProcess(materials: selectedMaterials)
                } label: {
                    Text("OK", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)

                // btn_cancel.bmp
                Button {
                    playSession.cancelItemMakingProcess()
                } label: {
                    Text("cancel", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
            }
        }
        .gameWindowTitle(Text(windowTitle))
        .gameWindowCloseAction {
            playSession.cancelItemMakingProcess()
        }
        .frame(width: 280)
        .onChange(of: itemID) {
            selectedMaterials = []
        }
    }

    private var itemName: String {
        gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: itemID) ?? "\(itemID)"
    }

    private var windowTitle: String {
        itemName + gameContext.messageStringTable.localizedMessageString(forID: 426)
    }

    private var headerTitle: String {
        itemName + gameContext.messageStringTable.localizedMessageString(forID: 427)
    }

    private var requiredMaterials: [String] {
        gameContext.metalProcessItemList.localizedRequiredMaterials(forItemID: itemID)
    }

    private var acceptsMaterials: Bool {
        JobID(rawValue: playSession.character.job)?.supportsForgeMaterials == true &&
            !nonMaterialTargetItemIDs.contains(itemID)
    }

    private var hasElementalStone: Bool {
        selectedMaterials.contains {
            elementalStoneItemIDs.contains($0)
        }
    }

    private var availableMaterials: [(itemID: Int, remainingCount: Int)] {
        forgeMaterialItemIDs.compactMap { materialID in
            let ownedCount = playSession.inventory.items.values
                .filter {
                    $0.itemID == materialID
                }
                .reduce(0) {
                    $0 + $1.amount
                }
            guard ownedCount > 0 else {
                return nil
            }
            let usedCount = selectedMaterials.filter({ $0 == materialID }).count
            return (itemID: materialID, remainingCount: ownedCount - usedCount)
        }
    }

    private func canAddMaterial(itemID: Int, remainingCount: Int) -> Bool {
        guard selectedMaterials.count < 3, remainingCount > 0 else {
            return false
        }
        if elementalStoneItemIDs.contains(itemID), hasElementalStone {
            return false
        }
        return true
    }
}

private struct ForgeMaterialSlotView: View {
    var itemID: Int?

    @Environment(GameContext.self) private var gameContext

    @State private var iconImage: Resources.Image?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(#colorLiteral(red: 0.9294117647, green: 0.9294117647, blue: 0.9294117647, alpha: 1)))
                .stroke(Color(#colorLiteral(red: 0.7019607843, green: 0.7019607843, blue: 0.7019607843, alpha: 1)), lineWidth: 1)

            if let iconImage {
                Image(decorative: iconImage.cgImage, scale: 1)
            }
        }
        .frame(width: 32, height: 32)
        .task(id: itemID) {
            if let itemID {
                iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: itemID)
            } else {
                iconImage = nil
            }
        }
    }
}

private struct ForgeMaterialPickerItemView: View {
    var itemID: Int
    var remainingCount: Int

    @Environment(GameContext.self) private var gameContext

    @State private var iconImage: Resources.Image?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack {
                if let iconImage {
                    Image(decorative: iconImage.cgImage, scale: 1)
                }
            }
            .frame(width: 28, height: 28)

            Text(verbatim: "\(remainingCount)")
                .font(.game(size: 10))
                .foregroundStyle(Color.gameLabel)
                .padding(.horizontal, 2)
                .background(Color.white.opacity(0.8))
        }
        .padding(2)
        .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
        .overlay {
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color(#colorLiteral(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)), lineWidth: 1)
        }
        .task(id: itemID) {
            iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: itemID)
        }
    }
}

private extension JobID {
    var supportsForgeMaterials: Bool {
        switch self {
        case .blacksmith, .whitesmith, .baby_blacksmith,
             .mechanic, .mechanic_t, .mechanic2, .mechanic_t2, .baby_mechanic, .baby_mechanic2, .mechanic_2nd,
             .meister, .meister2:
            true
        default:
            false
        }
    }
}

#Preview {
    ItemMakingProcessView(itemID: 1101)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
