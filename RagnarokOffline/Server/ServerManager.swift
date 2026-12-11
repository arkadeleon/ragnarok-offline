//
//  ServerManager.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/5/22.
//

import Foundation
import Observation
import rAthenaChar
import rAthenaCharPre
import rAthenaCommon
import rAthenaLogin
import rAthenaLoginPre
import rAthenaMap
import rAthenaMapPre
import rAthenaResources
import rAthenaWeb
import rAthenaWebPre

let serverWorkingDirectoryURL = URL.libraryDirectory.appending(path: "rathena", directoryHint: .isDirectory)

@MainActor
@Observable
final class ServerManager {
    private(set) var mode: ServerMode
    private(set) var configuration: ServerConfiguration

    private let renewalLoginServer = ServerModel(server: LoginServer.shared)
    private let renewalCharServer = ServerModel(server: CharServer.shared)
    private let renewalMapServer = ServerModel(server: MapServer.shared)
    private let renewalWebServer = ServerModel(server: WebServer.shared)

    private let prerenewalLoginServer = ServerModel(server: LoginServerPre.shared)
    private let prerenewalCharServer = ServerModel(server: CharServerPre.shared)
    private let prerenewalMapServer = ServerModel(server: MapServerPre.shared)
    private let prerenewalWebServer = ServerModel(server: WebServerPre.shared)

    private let serverResourceManager = ServerResourceManager()

    @ObservationIgnored private var serversToResume: [ServerModel] = []

    var loginServer: ServerModel {
        switch mode {
        case .prerenewal: prerenewalLoginServer
        case .renewal: renewalLoginServer
        }
    }

    var charServer: ServerModel {
        switch mode {
        case .prerenewal: prerenewalCharServer
        case .renewal: renewalCharServer
        }
    }

    var mapServer: ServerModel {
        switch mode {
        case .prerenewal: prerenewalMapServer
        case .renewal: renewalMapServer
        }
    }

    var webServer: ServerModel {
        switch mode {
        case .prerenewal: prerenewalWebServer
        case .renewal: renewalWebServer
        }
    }

    private var allServers: [ServerModel] {
        [loginServer, charServer, mapServer, webServer]
    }

    var allServersAreRunning: Bool {
        allServers.allSatisfy({ $0.status == .running })
    }

    init(mode: ServerMode, configuration: ServerConfiguration = ServerConfiguration()) {
        self.mode = mode
        self.configuration = configuration
    }

    func setMode(_ mode: ServerMode, configuration: ServerConfiguration) async {
        guard mode != self.mode else {
            self.configuration = configuration
            return
        }

        await stopAllServers()

        self.mode = mode
        self.configuration = configuration
    }

    func setConfiguration(_ configuration: ServerConfiguration) {
        self.configuration = configuration
    }

    func startServer(_ server: ServerModel) async throws {
        try await serverResourceManager.prepareWorkingDirectory(at: serverWorkingDirectoryURL, mode: mode, configuration: configuration)
        _ = await server.start()
    }

    func startAllServers() async throws {
        try await serverResourceManager.prepareWorkingDirectory(at: serverWorkingDirectoryURL, mode: mode, configuration: configuration)
        await startServers(allServers)
    }

    func stopServer(_ server: ServerModel) async {
        _ = await server.stop()
    }

    func stopAllServers() async {
        serversToResume.removeAll()
        await stopServers(allServers)
    }

    func pauseServers() async {
        serversToResume = allServers.filter({ $0.status == .running })
        await stopServers(serversToResume)
    }

    func resumeServers() async throws {
        let servers = serversToResume
        serversToResume.removeAll()

        try await serverResourceManager.prepareWorkingDirectory(at: serverWorkingDirectoryURL, mode: mode, configuration: configuration)
        await startServers(servers)
    }

    private func startServers(_ servers: [ServerModel]) async {
        await withTaskGroup(of: Void.self) { taskGroup in
            for server in servers {
                taskGroup.addTask {
                    _ = await server.start()
                }
            }
        }
    }

    private func stopServers(_ servers: [ServerModel]) async {
        await withTaskGroup(of: Void.self) { taskGroup in
            for server in servers {
                taskGroup.addTask {
                    _ = await server.stop()
                }
            }
        }
    }
}
