//
//  ItemMergeView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/27.
//

import RagnarokNetwork
import SwiftUI

/// Lists stackable duplicate items in the inventory that can be merged (`PACKET_ZC_MERGE_ITEM_OPEN`).
///
/// Triggered by:
/// - NPCs running the `mergeitem` script command
struct ItemMergeView: View {
    var indices: [Int]

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession

    @State private var selectedIndices: Set<Int> = []

    var body: some View {
        GameWindow {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 36, maximum: 36), spacing: 6)], spacing: 6) {
                    ForEach(items, id: \.index) { item in
                        let isSelected = selectedIndices.contains(item.index)

                        ZStack {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(isSelected ? Color(#colorLiteral(red: 0.8039215686, green: 0.8784313725, blue: 1, alpha: 1)) : Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
                                .stroke(isSelected ? Color.gameBoxBorder : Color(#colorLiteral(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)), lineWidth: 1)

                            InventoryItemView(item: item)
                        }
                        .frame(width: 36, height: 36)
                        .overlay(alignment: .bottomLeading) {
                            GameImage(isSelected ? "checkbox_1.bmp" : "checkbox_0.bmp")
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            toggleSelection(for: item)
                        }
                    }
                }
                .padding(8)
            }
            .frame(height: 168)
        } bottomBar: {
            GameBottomBar {
                // btn_ok.bmp
                Button {
                    playSession.mergeItems(at: orderedSelectedIndices)
                } label: {
                    Text("OK", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)

                // btn_cancel.bmp
                Button {
                    playSession.cancelItemMerge()
                } label: {
                    Text("cancel", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
            }
        }
        .gameWindowTitle(Text(gameContext.messageStringTable.localizedMessageString(forID: 2169)))
        .gameWindowCloseAction {
            playSession.cancelItemMerge()
        }
        .frame(width: 280)
        .onChange(of: indices) {
            selectedIndices = []
        }
    }

    private var items: [InventoryItem] {
        indices.compactMap { index in
            playSession.inventory.items[index]
        }
    }

    private var orderedSelectedIndices: [Int] {
        indices.filter {
            selectedIndices.contains($0)
        }
    }

    private func toggleSelection(for item: InventoryItem) {
        if selectedIndices.contains(item.index) {
            selectedIndices.remove(item.index)
        } else {
            selectedIndices.insert(item.index)
        }
    }
}

#Preview {
    ItemMergeView(indices: [2, 3])
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
