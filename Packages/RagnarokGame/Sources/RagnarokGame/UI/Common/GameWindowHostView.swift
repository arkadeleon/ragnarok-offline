//
//  GameWindowHostView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/29.
//

import SwiftUI

struct GameWindowHostView: View {
    @Environment(PlaySession.self) private var playSession
    @Environment(\.gameLayout) private var gameLayout

    var body: some View {
        if gameLayout.sizeClass == .regular {
            regularWindows
        } else {
            compactWindows
        }
    }

    private var compactWindows: some View {
        let windows = windowManager.openWindows
        let count = windows.count

        return ZStack(alignment: .top) {
            ForEach(Array(windows.enumerated()), id: \.element.id) { index, window in
                let depth = count - 1 - index
                let isTop = depth == 0
                let isVisible = depth <= 2
                let scale = max(0.88, 1 - CGFloat(depth) * 0.05)
                let yOffset = -CGFloat(min(depth, 2)) * 14

                windowContent(for: window)
                    .overlay {
                        if !isTop {
                            Color.black
                                .opacity(min(0.36, Double(depth) * 0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 3, style: .circular))
                                .allowsHitTesting(false)
                        }
                    }
                    .compositingGroup()
                    .shadow(
                        color: .black.opacity(isTop ? 0.28 : 0.14),
                        radius: isTop ? 8 : 4,
                        y: isTop ? 4 : 2
                    )
                    .scaleEffect(scale, anchor: .top)
                    .offset(y: yOffset)
                    .opacity(isVisible ? 1 : 0)
                    .allowsHitTesting(isTop)
                    .zIndex(Double(index))
                    .transition(.offset(y: 24).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3, bounce: 0.12), value: windows.map(\.id))
    }

    private var regularWindows: some View {
        ZStack {
            ForEach(Array(windowManager.openWindows.enumerated()), id: \.element.id) { index, window in
                DraggableGameWindow(windowID: window.id, windowManager: windowManager, viewportSize: gameLayout.size) {
                    windowContent(for: window)
                }
                .zIndex(Double(index))
            }
        }
    }

    private var windowManager: GameWindowManager {
        playSession.windowManager
    }

    @ViewBuilder
    private func windowContent(for window: GameWindowContent) -> some View {
        switch window {
        case .status:
            StatusView(status: playSession.playerStatus) {
                windowManager.close(.status)
            }
        case .equipment:
            EquipmentView {
                windowManager.close(.equipment)
            }
        case .inventory:
            InventoryView(inventory: playSession.inventory) {
                windowManager.close(.inventory)
            }
        case .skill:
            SkillListView(skillList: playSession.skillList) {
                windowManager.close(.skill)
            }
        case .options:
            OptionsView {
                windowManager.close(.options)
            }
        case .book(let book):
            BookView(book: book)
        case .warpList(let warpList):
            WarpListView(warpList: warpList)
        case .itemIdentify(let indices):
            ItemIdentifyView(indices: indices)
        case .itemComposition(let itemComposition):
            ItemCompositionView(cardIndex: itemComposition.cardIndex, equipIndices: itemComposition.equipIndices)
        case .itemRepair(let items):
            ItemRepairView(items: items)
        case .weaponRefine(let items):
            WeaponRefineView(items: items)
        case .itemRefinement:
            ItemRefinementView()
        case .itemRefinementProcess(let refinement):
            ItemRefinementProcessView(refinement: refinement)
        case .itemMaking(let list):
            ItemMakingView(list: list)
        case .itemMakingProcess(let itemID):
            ItemMakingProcessView(itemID: itemID)
        case .itemMerge(let indices):
            ItemMergeView(indices: indices)
        case .npcShop(let shop):
            NPCShopView(shop: shop)
        case .npcShopDealType:
            NPCShopDealTypeView()
        case .storage(let storage):
            StorageView(storage: storage)
        }
    }
}

private struct DraggableGameWindow<Content>: View where Content: View {
    var windowID: GameWindowID
    var windowManager: GameWindowManager
    var viewportSize: CGSize
    @ViewBuilder var content: Content

    @State private var windowSize: CGSize = .zero
    @State private var dragStartOffset: CGSize?

    var body: some View {
        let currentOffset = clampOffset(windowManager.offset(for: windowID))

        content
            .overlayPreferenceValue(GameTitleBarDragAreaPreferenceKey.self) { anchor in
                GeometryReader { proxy in
                    if let anchor {
                        let rect = proxy[anchor]
                        Color.clear
                            .contentShape(.rect)
                            .frame(width: rect.width, height: rect.height)
                            .position(x: rect.midX, y: rect.midY)
                            .gesture(dragGesture)
                    }
                }
            }
            .onGeometryChange(for: CGSize.self) { geometryProxy in
                geometryProxy.size
            } action: { size in
                windowSize = size
            }
            .compositingGroup()
            .shadow(color: .black.opacity(0.24), radius: 6, y: 3)
            .offset(currentOffset)
            .simultaneousGesture(
                TapGesture()
                    .onEnded {
                        windowManager.bringToFront(windowID)
                    }
            )
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { value in
                if dragStartOffset == nil {
                    windowManager.bringToFront(windowID)
                    dragStartOffset = clampOffset(windowManager.offset(for: windowID))
                }
                let baseOffset = dragStartOffset ?? .zero
                let proposedOffset = CGSize(
                    width: baseOffset.width + value.translation.width,
                    height: baseOffset.height + value.translation.height
                )
                windowManager.move(windowID, toOffset: clampOffset(proposedOffset))
            }
            .onEnded { _ in
                dragStartOffset = nil
            }
    }

    private func clampOffset(_ offset: CGSize) -> CGSize {
        guard viewportSize.width > 0, viewportSize.height > 0,
              windowSize.width > 0, windowSize.height > 0 else {
            return offset
        }

        let maxX = max(0, (viewportSize.width - windowSize.width) / 2)
        let maxY = max(0, (viewportSize.height - windowSize.height) / 2)

        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }
}
