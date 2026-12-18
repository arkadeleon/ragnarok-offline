//
//  AppModel.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2025/7/3.
//

import Foundation
import Observation
import RagnarokDatabase
import RagnarokGame
import RagnarokResources
import rAthenaCommon

@MainActor
@Observable
final class AppModel {
    let mainWindowID = "Main"

    let settings: SettingsModel

    let resourceProvider: ClientResourceProvider
    let resourceManager: ResourceManager

    private(set) var clientResourceStatus: ClientResourceStatus = .missing

    let localClientDirectory = File(node: .directory(localClientURL), location: .localClient)
    let remoteClientCacheDirectory = File(node: .directory(remoteClientCacheURL), location: .remoteClientCache)
    let gameSession: GameSession
    let chatSession: ChatSession

    let serverDirectory = File(node: .directory(serverWorkingDirectoryURL), location: .server)
    let serverManager: ServerManager

    private(set) var database: DatabaseModel

    let characterSimulator: CharacterSimulator
    let skillSimulator: SkillSimulator

    init() {
        settings = SettingsModel()

        resourceProvider = ClientResourceProvider(
            remoteClientURL: settings.remoteClientURL,
            isRemoteClientEnabled: settings.isRemoteClientEnabled
        )
        resourceManager = ResourceManager(resourceProvider: resourceProvider)

        gameSession = GameSession(resourceManager: resourceManager)
        chatSession = ChatSession(
            serverAddress: settings.serverAddress,
            serverPort: settings.serverPort
        )

        serverManager = ServerManager(
            mode: settings.serverMode,
            configuration: settings.makeServerConfiguration()
        )

        database = DatabaseModel(mode: settings.databaseMode, resourceManager: resourceManager)

        characterSimulator = CharacterSimulator(resourceManager: resourceManager)
        skillSimulator = SkillSimulator()

        updateClientResourceStatus()

        observeRemoteClientSettings()
        observeServerMode()
        observeServerConfiguration()
        observeDatabaseMode()

        setupHelpFile()
    }

    private func updateClientResourceStatus() {
        if resourceProvider.hasLocalResources {
            clientResourceStatus = .local
        } else if settings.isRemoteClientEnabled, settings.remoteClientURL != nil {
            clientResourceStatus = .remote
        } else {
            clientResourceStatus = .missing
        }

        ClientResourceTip.isClientResourceAvailable = clientResourceStatus.isAvailable
    }

    private func observeRemoteClientSettings() {
        withObservationTracking {
            _ = settings.isRemoteClientEnabled
            _ = settings.remoteClientURL
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else {
                    return
                }

                self.observeRemoteClientSettings()

                await self.resourceProvider.configure(
                    remoteClientURL: self.settings.remoteClientURL,
                    isRemoteClientEnabled: self.settings.isRemoteClientEnabled
                )
                await self.resourceManager.clearCaches()

                self.updateClientResourceStatus()
            }
        }
    }

    private func observeServerMode() {
        withObservationTracking {
            _ = settings.serverMode
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else {
                    return
                }

                self.observeServerMode()

                await self.serverManager.setMode(
                    self.settings.serverMode,
                    configuration: self.settings.makeServerConfiguration()
                )
            }
        }
    }

    private func observeServerConfiguration() {
        withObservationTracking {
            _ = settings.serverConfigurationPreferences
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else {
                    return
                }

                self.observeServerConfiguration()

                self.serverManager.setConfiguration(self.settings.makeServerConfiguration())
            }
        }
    }

    private func observeDatabaseMode() {
        withObservationTracking {
            _ = settings.databaseMode
        } onChange: { [weak self] in
            Task { @MainActor in
                guard let self else {
                    return
                }

                self.observeDatabaseMode()

                self.database = DatabaseModel(mode: self.settings.databaseMode, resourceManager: self.resourceManager)
            }
        }
    }

    private func setupHelpFile() {
        let helpFileURL = localClientURL.appending(component: "HELP.md")
        guard !FileManager.default.fileExists(atPath: helpFileURL.path) else {
            return
        }
        guard let bundleURL = Bundle.main.url(forResource: "HELP", withExtension: "md") else {
            return
        }
        try? FileManager.default.copyItem(at: bundleURL, to: helpFileURL)
    }
}
