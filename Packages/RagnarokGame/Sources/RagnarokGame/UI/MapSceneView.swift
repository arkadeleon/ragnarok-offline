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
    @State private var isWorldMapPresented = false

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
            MapObjectOverlayView(overlayState: runtime.overlayState)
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
                    let isCompact = gameLayout.sizeClass != .regular
                    switch item {
                    case .status:
                        playSession.windowManager.toggle(.status, isCompact: isCompact)
                    case .equipment:
                        playSession.windowManager.toggle(.equipment, isCompact: isCompact)
                    case .inventory:
                        playSession.windowManager.toggle(.inventory, isCompact: isCompact)
                    case .skill:
                        playSession.windowManager.toggle(.skill, isCompact: isCompact)
                    case .worldMap:
                        isWorldMapPresented.toggle()
                    case .options:
                        playSession.windowManager.toggle(.options, isCompact: isCompact)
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
        .overlay(alignment: .top) {
            BroadcastBannerView(broadcasts: playSession.messageCenter.broadcasts)
                .padding(.top, 16)
                .padding(.horizontal, 16)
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
        .overlay {
            NPCOverlayView(illustration: playSession.illustration, dialog: playSession.dialog)
        }
        .overlay(alignment: .center) {
            GameWindowHostView()
        }
        .overlay(alignment: .center) {
            if isWorldMapPresented {
                WorldMapView(currentMapName: runtime.scene.mapName) {
                    isWorldMapPresented = false
                }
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
