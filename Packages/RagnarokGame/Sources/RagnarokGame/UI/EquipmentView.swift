//
//  EquipmentView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/2/2.
//

import RagnarokConstants
import RagnarokModels
import RagnarokResources
import RagnarokSprites
import SwiftUI

struct EquipmentView: View {
    var onClose: () -> Void = {}

    @Environment(GameSession.self) private var gameSession
    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    @State private var characterAnimation: SpriteAnimation?

    var body: some View {
        GameWindow {
            // basic_interface/equipwin_bg.bmp
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    EquipmentLeftSlotRow(label: "head", location: .head_top)
                    EquipmentSlotDivider()
                    EquipmentLeftSlotRow(label: "head", location: .head_mid)
                    EquipmentSlotDivider()
                    EquipmentLeftSlotRow(label: "R-hand", location: .right_hand)
                    EquipmentSlotDivider()
                    EquipmentLeftSlotRow(label: "robe", location: .garment)
                    EquipmentSlotDivider()
                    EquipmentLeftSlotRow(label: "acc.1", location: .right_accessory)
                }
                .frame(width: 120)

                EquipmentCharacterView(characterAnimation: characterAnimation)

                VStack(spacing: 0) {
                    EquipmentRightSlotRow(label: "head", location: .head_low)
                    EquipmentSlotDivider()
                    EquipmentRightSlotRow(label: "body", location: .armor)
                    EquipmentSlotDivider()
                    EquipmentRightSlotRow(label: "L-hand", location: .left_hand)
                    EquipmentSlotDivider()
                    EquipmentRightSlotRow(label: "shoes", location: .shoes)
                    EquipmentSlotDivider()
                    EquipmentRightSlotRow(label: "acc.2", location: .left_accessory)
                }
                .frame(width: 120)
            }
            .frame(height: 134)
        } bottomBar: {
            GameBottomBar {
                // basic_interface/btn_e_off_a.bmp
                Button {
                    gameSession.audioPlayer.playButtonSoundEffect()
                    playSession.unequipAllItems()
                } label: {
                    Text("Unequip All", bundle: #bundle)
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.game)
                .fixedSize(horizontal: true, vertical: false)
                .frame(height: 20)
                .disabled(!hasEquippedItems)
            }
        }
        .gameWindowTitle(Text(gameContext.messageStringTable.localizedMessageString(forID: 104)))
        .gameWindowCloseAction(onClose)
        .frame(width: 320)
        .task {
            characterAnimation = await gameSession.characterAnimation(for: playSession.character)
        }
    }

    private var hasEquippedItems: Bool {
        playSession.inventory.items.values.contains(where: \.isEquipped)
    }
}

private struct EquipmentCharacterView: View {
    var characterAnimation: SpriteAnimation?

    var body: some View {
        ZStack {
            GameStripeView()

            GameCharacterShadowView()
                .offset(y: 50)

            if let characterAnimation, let firstFrame = characterAnimation.firstFrame {
                Image(decorative: firstFrame, scale: 2)
                    .offset(y: 10)
            }
        }
    }
}

private struct EquipmentLeftSlotRow: View {
    var label: String
    var location: EquipPositions

    var body: some View {
        HStack(spacing: 4) {
            EquipmentSlotImage(location: location)
            EquipmentSlotLabel(label: label, location: location, alignment: .leading)
        }
        .padding(.horizontal, 4)
        .frame(height: 26)
    }
}

private struct EquipmentRightSlotRow: View {
    var label: String
    var location: EquipPositions

    var body: some View {
        HStack(spacing: 4) {
            EquipmentSlotLabel(label: label, location: location, alignment: .trailing)
            EquipmentSlotImage(location: location)
        }
        .padding(.horizontal, 4)
        .frame(height: 26)
    }
}

private struct EquipmentSlotLabel: View {
    var label: String
    var location: EquipPositions
    var alignment: HorizontalAlignment

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    private var itemName: String? {
        guard let item = playSession.inventory.item(equippedAt: location) else {
            return nil
        }
        return gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID)
    }

    var body: some View {
        ZStack {
            Text(label)
                .font(.game(size: 10))
                .foregroundStyle(Color(#colorLiteral(red: 0.8823529412, green: 0.8941176471, blue: 0.9137254902, alpha: 1)))
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
                .offset(y: 5)

            if let itemName {
                Text(itemName)
                    .font(.game(size: 10))
                    .foregroundStyle(Color(#colorLiteral(red: 0.3333333333, green: 0.3333333333, blue: 0.3333333333, alpha: 1)))
                    .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
                    .lineLimit(2)
            }
        }
    }
}

private struct EquipmentSlotImage: View {
    var location: EquipPositions

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    @State private var iconImage: Resources.Image?

    private var equippedItem: InventoryItem? {
        playSession.inventory.item(equippedAt: location)
    }

    var body: some View {
        ZStack {
            GameItemShadowView()
                .offset(y: 5)

            if let iconImage {
                Image(decorative: iconImage.cgImage, scale: 1)
            }
        }
        .frame(width: 26, height: 26)
        .task(id: equippedItem?.itemID) {
            if let equippedItem {
                iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: equippedItem.itemID)
            } else {
                iconImage = nil
            }
        }
    }
}

private struct EquipmentSlotDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.gameBoxBorder)
            .frame(height: 1)
            .padding(.horizontal, 6)
    }
}

#Preview {
    EquipmentView()
        .padding()
        .environment(GameSession.testing)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
