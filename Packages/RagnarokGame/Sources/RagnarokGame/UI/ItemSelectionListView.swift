//
//  ItemSelectionListView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/25.
//

import RagnarokResources
import SwiftUI

struct ItemSelectionEntry: Equatable, Identifiable {
    var id: Int
    var itemID: Int
    var name: String
}

struct ItemSelectionListView: View {
    var title: String
    var entries: [ItemSelectionEntry]
    var onConfirm: (ItemSelectionEntry) -> Void
    var onCancel: () -> Void

    @State private var selectedIndex = 0

    var body: some View {
        GameWindow {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                        ItemSelectionRow(entry: entry, isSelected: selectedIndex == index)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedIndex = index
                            }
                    }
                }
            }
            .frame(height: 140)
            .background(Color(#colorLiteral(red: 0.9764705882, green: 0.9764705882, blue: 0.9764705882, alpha: 1)))
            .padding(5)
        } bottomBar: {
            GameBottomBar {
                // btn_ok.bmp
                Button {
                    guard entries.indices.contains(selectedIndex) else {
                        return
                    }
                    onConfirm(entries[selectedIndex])
                } label: {
                    Text("OK", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
                .disabled(!entries.indices.contains(selectedIndex))

                // btn_cancel.bmp
                Button {
                    onCancel()
                } label: {
                    Text("cancel", bundle: #bundle)
                }
                .buttonStyle(.game)
                .frame(width: 42, height: 20)
            }
        }
        .gameWindowTitle(Text(title))
        .gameWindowCloseAction(onCancel)
        .frame(width: 280)
        .onChange(of: entries) {
            selectedIndex = 0
        }
    }
}

private struct ItemSelectionRow: View {
    var entry: ItemSelectionEntry
    var isSelected: Bool

    @Environment(GameContext.self) private var gameContext

    @State private var iconImage: Resources.Image?

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                if let iconImage {
                    Image(decorative: iconImage.cgImage, scale: 1)
                }
            }
            .frame(width: 24, height: 24)

            Text(entry.name)
                .font(.game())
                .foregroundStyle(Color.gameLabel)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 5)
        .padding(.vertical, 3)
        .background(isSelected ? Color(#colorLiteral(red: 0.8039215686, green: 0.8784313725, blue: 1, alpha: 1)) : .clear)
        .task(id: entry.itemID) {
            iconImage = try? await gameContext.resourceManager.itemIconImage(forItemID: entry.itemID)
        }
    }
}

#Preview {
    ItemSelectionListView(
        title: "Item Appraisal",
        entries: [
            ItemSelectionEntry(id: 2, itemID: 1101, name: "Sword"),
            ItemSelectionEntry(id: 3, itemID: 2101, name: "+4 Guard"),
        ],
        onConfirm: { _ in },
        onCancel: {}
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .environment(GameContext.testing)
}
