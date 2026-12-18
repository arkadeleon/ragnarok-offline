//
//  ContentView.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2023/1/13.
//

import RagnarokGame
import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(AppModel.self) private var appModel

    @AppStorage("hasCompletedWelcome") private var hasCompletedWelcome = false

    @Namespace private var settingsNamespace

    @State private var selectedItem: SidebarItem?
    @State private var isSettingsPresented = false
    @State private var isWelcomePresented = false
    @State private var incomingFile: File?

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selectedItem)
                .toolbar {
                    #if DEBUG
                    ToolbarItem {
                        Button {
                            isWelcomePresented.toggle()
                        } label: {
                            Image(systemName: "questionmark")
                        }
                    }

                    #if os(iOS) || os(macOS)
                    if #available(iOS 26.0, macOS 26.0, *) {
                        ToolbarSpacer()
                    }
                    #endif
                    #endif

                    ToolbarItem {
                        Button {
                            isSettingsPresented.toggle()
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .matchedTransitionSource(id: "settings", in: settingsNamespace)
                    }
                }
        } detail: {
            if let item = selectedItem {
                NavigationStack {
                    detailView(for: item)
                        .toolbarTitleDisplayMode(.inline)
                        .navigationDestinations(appModel: appModel)
                }
                // Switching the database mode creates a new database, so the pages built from the old one start over.
                .id(ObjectIdentifier(appModel.database))
            }
        }
        .sheet(isPresented: $isSettingsPresented) {
            NavigationStack {
                SettingsView()
            }
            .interactiveDismissDisabled()
            .adaptiveSheetSizing()
            .adaptiveNavigationTransition(sourceID: "settings", in: settingsNamespace)
            .environment(appModel.settings)
        }
        .sheet(isPresented: $isWelcomePresented) {
            WelcomeView {
                hasCompletedWelcome = true
                isWelcomePresented = false
            }
            .adaptiveSheetSizing()
        }
        .sheet(item: $incomingFile) { file in
            NavigationStack {
                FilePreviewView(file: file, resourceManager: appModel.resourceManager)
                    .toolbar {
                        ToolbarCloseButton {
                            incomingFile = nil
                        }
                    }
            }
            .adaptiveSheetSizing()
        }
        .onAppear {
            selectDefaultItemIfNeeded()

            if !hasCompletedWelcome {
                isWelcomePresented = true
                incomingFile = nil
            }
        }
        .onChange(of: sizeClass) {
            selectDefaultItemIfNeeded()
        }
        .onOpenURL { url in
            guard hasCompletedWelcome, !isWelcomePresented else {
                return
            }

            incomingFile = File(node: .regularFile(url), location: .external)
        }
        #if PATRON_FEATURE
        .task(id: scenePhase) {
            if scenePhase == .active {
                await appModel.settings.patron.refreshEntitlements()
            }
        }
        #endif
    }

    @ViewBuilder private func detailView(for item: SidebarItem) -> some View {
        switch item {
        case .localClientFiles:
            LocalClientFilesView(directory: appModel.localClientDirectory)
        case .remoteClientFiles:
            RemoteClientFilesView(directory: appModel.remoteClientCacheDirectory)
                .environment(appModel.settings)
        case .gameClient:
            GameClientView(
                resourceManager: appModel.resourceManager,
                isClientResourceAvailable: appModel.clientResourceStatus.isAvailable
            )
            .environment(appModel.settings)
        case .chatClient:
            ChatClientView()
                .environment(appModel.chatSession)
        case .serverFiles:
            ServerFilesView(directory: appModel.serverDirectory)
        case .loginServer:
            ServerView(server: appModel.serverManager.loginServer, serverManager: appModel.serverManager)
        case .charServer:
            ServerView(server: appModel.serverManager.charServer, serverManager: appModel.serverManager)
        case .mapServer:
            ServerView(server: appModel.serverManager.mapServer, serverManager: appModel.serverManager)
        case .webServer:
            ServerView(server: appModel.serverManager.webServer, serverManager: appModel.serverManager)
        case .itemDatabase:
            ItemDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .jobDatabase:
            JobDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .mapDatabase:
            MapDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .monsterDatabase:
            MonsterDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .skillDatabase:
            SkillDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .statusChangeDatabase:
            StatusChangeDatabaseView()
                .environment(appModel.database)
                .environment(appModel.settings)
        case .characterSimulator:
            if appModel.clientResourceStatus.isAvailable {
                CharacterSimulatorView()
                    .environment(appModel.characterSimulator)
                    .environment(appModel.database)
            } else {
                ClientResourceUnavailableView()
                    .navigationTitle(Text("Character Simulator", tableName: "CharacterSimulator"))
                    .environment(appModel.settings)
            }
        case .skillSimulator:
            SkillSimulatorView()
                .environment(appModel.skillSimulator)
                .environment(appModel.database)
                .environment(appModel.settings)
        case .mapViewer:
            if appModel.clientResourceStatus.isAvailable {
                MapViewer(resourceManager: appModel.resourceManager)
                    .environment(appModel.database)
            } else {
                ClientResourceUnavailableView()
                    .navigationTitle(Text("Map Viewer", tableName: "MapViewer"))
                    .environment(appModel.settings)
            }
        case .effectViewer:
            if appModel.clientResourceStatus.isAvailable {
                EffectViewer(resourceManager: appModel.resourceManager)
            } else {
                ClientResourceUnavailableView()
                    .navigationTitle(Text("Effect Viewer", tableName: "EffectViewer"))
                    .environment(appModel.settings)
            }
        }
    }

    private func selectDefaultItemIfNeeded() {
        if sizeClass != .compact, selectedItem == nil {
            selectedItem = .localClientFiles
        }
    }
}

extension View {
    func navigationDestinations(appModel: AppModel) -> some View {
        self.navigationDestination(for: File.self) { file in
                if file.hasFiles {
                    FilesView(directory: file)
                } else {
                    FilePreviewView(file: file, resourceManager: appModel.resourceManager)
                }
            }
            .navigationDestination(for: FileGroup.self) { fileGroup in
                FileGroupView(group: fileGroup)
            }
            .navigationDestination(for: ItemModel.self) { item in
                ItemDetailView(item: item)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.CraftSourceList.self) { craftSourceList in
                CraftSourceListView(craftSourceList: craftSourceList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.DropSourceList.self) { dropSourceList in
                DropSourceListView(dropSourceList: dropSourceList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.ItemComboList.self) { itemComboList in
                ItemComboListView(itemComboList: itemComboList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.ObtainSourceList.self) { obtainSourceList in
                ObtainSourceListView(obtainSourceList: obtainSourceList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.RecipeProductList.self) { recipeProductList in
                RecipeProductListView(recipeProductList: recipeProductList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemModel.ShopNPCList.self) { shopNPCList in
                ShopNPCListView(shopNPCList: shopNPCList)
                    .environment(appModel.database)
            }
            .navigationDestination(for: ItemGroupModel.self) { itemGroup in
                ItemGroupDetailView(itemGroup: itemGroup)
                    .environment(appModel.database)
            }
            .navigationDestination(for: JobModel.self) { job in
                JobDetailView(job: job)
                    .environment(appModel.database)
            }
            .navigationDestination(for: MapModel.self) { map in
                MapDetailView(map: map)
                    .environment(appModel.database)
            }
            .navigationDestination(for: MonsterModel.self) { monster in
                MonsterDetailView(monster: monster)
                    .environment(appModel.database)
            }
            .navigationDestination(for: MonsterSummonModel.self) { monsterSummon in
                MonsterSummonDetailView(monsterSummon: monsterSummon)
                    .environment(appModel.database)
            }
            .navigationDestination(for: NPCModel.self) { npc in
                NPCDetailView(npc: npc)
                    .environment(appModel.database)
            }
            .navigationDestination(for: SkillModel.self) { skill in
                SkillDetailView(skill: skill)
                    .environment(appModel.database)
            }
            .navigationDestination(for: StatusChangeModel.self) { statusChange in
                StatusChangeDetailView(statusChange: statusChange)
                    .environment(appModel.database)
            }
    }
}
