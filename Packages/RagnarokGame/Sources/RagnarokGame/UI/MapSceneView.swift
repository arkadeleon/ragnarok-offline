//
//  MapSceneView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/5/30.
//

import SwiftUI

struct MapSceneView: View {
    var runtime: MapSceneRuntime

    #if os(visionOS)
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    #endif

    @Environment(PlaySession.self) private var playSession
    @Environment(\.gameLayout) private var gameLayout

    @State private var actionBarHeight: CGFloat = 0
    @State private var presentedMenuItem: MenuItem?

    var body: some View {
        ZStack {
            #if os(visionOS)
            Color.clear
                .onAppear {
                    Task {
                        await openImmersiveSpace(id: GameSession.immersiveSpaceID)
                    }
                }
                .onDisappear {
                    Task {
                        await dismissImmersiveSpace()
                    }
                }
            #else
            MapView(runtime: runtime)
            #endif
        }
        .overlay(alignment: .bottomLeading) {
            #if os(macOS)
            ChatBoxView()
                .frame(width: 440)
            #endif
        }
        .overlay(alignment: .bottomTrailing) {
            if gameLayout.sizeClass != .compactWidth {
                actionBar
                    .padding(.trailing, 16)
                    .padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) {
            if gameLayout.sizeClass == .compactWidth {
                actionBar
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 16)
                    .padding(.bottom, ChatBoxView.contentHeight(for: .compact) + 8)
            }
        }
        .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 0) {
                BasicInfoView(character: playSession.character, status: playSession.playerStatus)

                MenuView { item in
                    if item == presentedMenuItem {
                        presentedMenuItem = nil
                    } else {
                        presentedMenuItem = item
                    }
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            VStack(alignment: .trailing, spacing: 8) {
                MinimapView(scene: runtime.scene)

                StatusIconBarView(statusChanges: playSession.statusChanges)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.top, 16)
            .padding(.trailing, 16)
            .padding(.bottom, statusIconBarBottomPadding)
        }
        .ignoresSafeArea()
        .overlay {
            #if os(iOS)
            ChatBoxView()
                .frame(width: chatBoxWidth)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: gameLayout.sizeClass == .compactWidth ? .bottom : .bottomLeading)
                .ignoresSafeArea(.container)
            #endif
        }
        .overlay(alignment: .center) {
            if let item = presentedMenuItem {
                switch item {
                case .status:
                    StatusView(status: playSession.playerStatus) {
                        presentedMenuItem = nil
                    }
                case .equipment:
                    EquipmentView {
                        presentedMenuItem = nil
                    }
                case .inventory:
                    InventoryView(inventory: playSession.inventory) {
                        presentedMenuItem = nil
                    }
                case .skill:
                    SkillListView(skillList: playSession.skillList) {
                        presentedMenuItem = nil
                    }
                case .worldMap:
                    WorldMapView(currentMapName: runtime.scene.mapName) {
                        presentedMenuItem = nil
                    }
                case .options:
                    OptionsView(isPlayerDead: runtime.scene.state.isPlayerDead) {
                        presentedMenuItem = nil
                    }
                }
            }
        }
        .overlay {
            NPCOverlayView(illustration: playSession.illustration, dialog: playSession.dialog)
        }
        .overlay(alignment: .center) {
            if let book = playSession.book {
                BookView(book: book)
            }
            if let warpList = playSession.warpList {
                WarpListView(warpList: warpList)
            }
            if let itemIdentifyIndices = playSession.itemIdentifyIndices {
                ItemIdentifyView(indices: itemIdentifyIndices)
            }
            if let itemComposition = playSession.itemComposition {
                ItemCompositionView(cardIndex: itemComposition.cardIndex, equipIndices: itemComposition.equipIndices)
            }
            if let repairItems = playSession.repairItems {
                ItemRepairView(items: repairItems)
            }
            if let weaponRefineItems = playSession.weaponRefineItems {
                WeaponRefineView(items: weaponRefineItems)
            }
            if let itemRefinement = playSession.itemRefinement {
                ItemRefinementView(refinement: itemRefinement)
            }
            if let itemMakingList = playSession.itemMakingList {
                ItemMakingView(list: itemMakingList)
            }
            if let itemMakingProcessItemID = playSession.itemMakingProcessItemID {
                ItemMakingProcessView(itemID: itemMakingProcessItemID)
            }
            if let itemMergeIndices = playSession.itemMergeIndices {
                ItemMergeView(indices: itemMergeIndices)
            }
            if let npcShop = playSession.npcShop {
                NPCShopView(shop: npcShop)
            }
            if playSession.dealSelectionNPCID != nil {
                NPCShopDealTypeView()
            }
            if let storage = playSession.storage {
                StorageView(storage: storage)
            }
        }
        .onChange(of: runtime.scene.state.isPlayerDead) { _, newValue in
            if newValue {
                presentedMenuItem = .options
            } else if presentedMenuItem == .options {
                presentedMenuItem = nil
            }
        }
        .onChange(of: playSession.storage != nil) { _, isStorageOpen in
            if isStorageOpen {
                presentedMenuItem = nil
            }
        }
    }

    private var actionBar: some View {
        ActionBarView(
            selectedTargetType: runtime.scene.state.selectedTargetType,
            onTargetAction: {
                runtime.scene.performTargetAction()
            },
            onSelectNextTarget: {
                runtime.selectNextTarget()
            },
            onDeselectTarget: {
                runtime.scene.selectTarget(nil)
            },
            onPickup: {
                runtime.scene.pickUpNearestItem()
            },
            onSit: {
                runtime.scene.toggleSit()
            },
            onShortcut: { shortcut in
                playSession.useShortcut(shortcut)
            }
        )
        .onGeometryChange(for: CGFloat.self) { geometryProxy in
            geometryProxy.size.height
        } action: { height in
            actionBarHeight = height
        }
    }

    private var chatBoxWidth: CGFloat {
        switch gameLayout.sizeClass {
        case .compactWidth:
            gameLayout.size.width - 16 * 2
        case .compactHeight:
            280
        case .regular:
            360
        }
    }

    private var statusIconBarBottomPadding: CGFloat {
        switch gameLayout.sizeClass {
        case .compactWidth:
            ChatBoxView.contentHeight(for: .compact) + 8 + actionBarHeight + 8
        case .compactHeight, .regular:
            16 + actionBarHeight + 8
        }
    }
}
