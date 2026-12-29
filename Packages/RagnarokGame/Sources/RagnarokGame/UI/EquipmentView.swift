//
//  EquipmentView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/2/2.
//

import RagnarokConstants
import RagnarokNetwork
import RagnarokResources
import RagnarokSprites
import SwiftUI

struct EquipmentView: View {
    var onClose: () -> Void = {}

    @Environment(GameSession.self) private var gameSession
    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession
    @Environment(\.gameLayout) private var gameLayout

    @State private var characterAnimation: SpriteAnimation?
    @State private var isShowingSwapEquipment = false

    var body: some View {
        let isVertical = gameLayout.sizeClass != .compactHeight
        let layout = isVertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))

        GameWindow {
            layout {
                // basic_interface/equipwin_bg.bmp
                EquipmentPanelView(characterAnimation: characterAnimation, style: .standard) { location in
                    playSession.inventory.item(equippedAt: location)
                }
                .zIndex(1)

                if isShowingSwapEquipment {
                    // swap_equipment/equipwin_bg2_change.bmp
                    EquipmentPanelView(characterAnimation: characterAnimation, style: .swap) { location in
                        playSession.inventory.item(swapEquippedAt: location)
                    }
                    .overlay(alignment: isVertical ? .top : .leading) {
                        if isVertical {
                            Rectangle()
                                .fill(Color.gameBoxBorder)
                                .frame(height: 1)
                        } else {
                            Rectangle()
                                .fill(Color.gameBoxBorder)
                                .frame(width: 1)
                        }
                    }
                    .transition(.move(edge: isVertical ? .top : .leading).combined(with: .opacity))
                    .zIndex(0)
                }
            }
            .frame(
                width: isShowingSwapEquipment && !isVertical ? 640 : 320,
                height: isShowingSwapEquipment && isVertical ? 268 : 134,
                alignment: .topLeading
            )
            .clipped()
        } bottomBar: {
            GameBottomBar {
                // basic_interface/btn_e_off_a.bmp
                Button {
                    playSession.unequipAllItems()
                } label: {
                    Text("unequip all", bundle: #bundle)
                        .padding(.horizontal, 6)
                }
                .buttonStyle(.game)
                .fixedSize(horizontal: true, vertical: false)
                .frame(height: 20)
                .disabled(!hasEquippedItems)

                Spacer()

                if isShowingSwapEquipment {
                    // swap_equipment/btn_change2_normal.bmp
                    Button {
                        playSession.swapAllEquipItems()
                    } label: {
                        Text("change", bundle: #bundle)
                            .padding(.horizontal, 6)
                    }
                    .buttonStyle(.game)
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(height: 20)
                    .disabled(!hasSwapEquippedItems)
                    .transition(.opacity)

                    Spacer()
                }

                // basic_interface/btn_e_change_a.bmp
                Button {
                    withAnimation(.snappy(duration: 0.25)) {
                        isShowingSwapEquipment.toggle()
                    }
                } label: {
                    Group {
                        if isShowingSwapEquipment {
                            Text("hide swap", bundle: #bundle)
                        } else {
                            Text("show swap", bundle: #bundle)
                        }
                    }
                    .padding(.horizontal, 6)
                }
                .buttonStyle(.game)
                .fixedSize(horizontal: true, vertical: false)
                .frame(height: 20)
            }
        }
        .gameWindowTitle(Text(gameContext.messageStringTable.localizedMessageString(forID: 104)))
        .gameWindowCloseAction(onClose)
        .frame(width: isShowingSwapEquipment && !isVertical ? 640 : 320)
        .task {
            characterAnimation = await gameSession.characterAnimation(for: playSession.character)
        }
    }

    private var hasEquippedItems: Bool {
        playSession.inventory.items.values.contains(where: \.isEquipped)
    }

    private var hasSwapEquippedItems: Bool {
        !playSession.inventory.swapEquipPositions.isEmpty
    }
}

private enum EquipmentPanelStyle {
    case standard
    case swap

    var backgroundColor: Color {
        switch self {
        case .standard:
            Color.white
        case .swap:
            Color(#colorLiteral(red: 1, green: 0.9803921569, blue: 0.9725490196, alpha: 1))
        }
    }

    var stripeColor: Color {
        switch self {
        case .standard:
            Color(#colorLiteral(red: 0.9490196078, green: 0.9490196078, blue: 0.9490196078, alpha: 1))
        case .swap:
            Color(#colorLiteral(red: 0.9647058824, green: 0.9058823529, blue: 0.8745098039, alpha: 1))
        }
    }

    var characterShadowColor: Color {
        switch self {
        case .standard:
            Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.4))
        case .swap:
            Color(#colorLiteral(red: 0.7725490196, green: 0.6352941176, blue: 0.5725490196, alpha: 1))
        }
    }

    var itemShadowColor: Color {
        switch self {
        case .standard:
            Color(#colorLiteral(red: 0.7176470588, green: 0.7607843137, blue: 0.8470588235, alpha: 1))
        case .swap:
            Color(#colorLiteral(red: 0.8823529412, green: 0.7568627451, blue: 0.7019607843, alpha: 1))
        }
    }

    var dividerColor: Color {
        switch self {
        case .standard:
            Color.gameBoxBorder
        case .swap:
            Color(#colorLiteral(red: 0.7725490196, green: 0.6352941176, blue: 0.5725490196, alpha: 1))
        }
    }

    var placeholderColor: Color {
        switch self {
        case .standard:
            Color(#colorLiteral(red: 0.8823529412, green: 0.8941176471, blue: 0.9137254902, alpha: 1))
        case .swap:
            Color(#colorLiteral(red: 0.8745098039, green: 0.8352941176, blue: 0.8156862745, alpha: 1))
        }
    }
}

private struct EquipmentPanelView: View {
    var characterAnimation: SpriteAnimation?
    var style: EquipmentPanelStyle
    var item: (EquipPositions) -> InventoryItem?

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                EquipmentLeftSlotRow(label: "head", item: item(.head_top), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentLeftSlotRow(label: "head", item: item(.head_mid), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentLeftSlotRow(label: "R-hand", item: item(.right_hand), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentLeftSlotRow(label: "robe", item: item(.garment), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentLeftSlotRow(label: "acc.1", item: item(.right_accessory), style: style)
            }
            .frame(width: 120)

            EquipmentCharacterView(characterAnimation: characterAnimation, style: style)

            VStack(spacing: 0) {
                EquipmentRightSlotRow(label: "head", item: item(.head_low), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentRightSlotRow(label: "body", item: item(.armor), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentRightSlotRow(label: "L-hand", item: item(.left_hand), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentRightSlotRow(label: "shoes", item: item(.shoes), style: style)
                EquipmentSlotDivider(color: style.dividerColor)
                EquipmentRightSlotRow(label: "acc.2", item: item(.left_accessory), style: style)
            }
            .frame(width: 120)
        }
        .frame(width: 320, height: 134)
        .background(style.backgroundColor)
    }
}

private struct EquipmentCharacterView: View {
    var characterAnimation: SpriteAnimation?
    var style: EquipmentPanelStyle

    var body: some View {
        ZStack {
            Canvas { context, size in
                var y: CGFloat = 0
                while y < size.height {
                    let stripe = Path(CGRect(x: 0, y: y, width: size.width, height: 2))
                    context.fill(stripe, with: .color(style.stripeColor))
                    y += 4
                }
            }
            .background(style.backgroundColor)

            Ellipse()
                .fill(style.characterShadowColor)
                .blur(radius: 2)
                .frame(width: 36, height: 24)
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
    var item: InventoryItem?
    var style: EquipmentPanelStyle

    var body: some View {
        HStack(spacing: 4) {
            EquipmentSlotImage(item: item, style: style)
            EquipmentSlotLabel(label: label, item: item, alignment: .leading, style: style)
        }
        .padding(.horizontal, 4)
        .frame(height: 26)
    }
}

private struct EquipmentRightSlotRow: View {
    var label: String
    var item: InventoryItem?
    var style: EquipmentPanelStyle

    var body: some View {
        HStack(spacing: 4) {
            EquipmentSlotLabel(label: label, item: item, alignment: .trailing, style: style)
            EquipmentSlotImage(item: item, style: style)
        }
        .padding(.horizontal, 4)
        .frame(height: 26)
    }
}

private struct EquipmentSlotLabel: View {
    var label: String
    var item: InventoryItem?
    var alignment: HorizontalAlignment
    var style: EquipmentPanelStyle

    @Environment(GameContext.self) private var gameContext

    private var itemName: String? {
        guard let item else {
            return nil
        }
        return gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: item.itemID)
    }

    var body: some View {
        ZStack {
            Text(label)
                .font(.game(size: 10))
                .foregroundStyle(style.placeholderColor)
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
    var item: InventoryItem?
    var style: EquipmentPanelStyle

    @Environment(GameContext.self) private var gameContext

    @State private var iconImage: Resources.Image?

    var body: some View {
        ZStack {
            Ellipse()
                .fill(style.itemShadowColor)
                .blur(radius: 1.5)
                .frame(width: 25, height: 12)
                .offset(y: 5)

            if let iconImage {
                Image(decorative: iconImage.cgImage, scale: 1)
            }
        }
        .frame(width: 26, height: 26)
        .task(id: item?.itemID) {
            if let item {
                iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: item.itemID)
            } else {
                iconImage = nil
            }
        }
    }
}

private struct EquipmentSlotDivider: View {
    var color: Color

    var body: some View {
        Rectangle()
            .fill(color)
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
