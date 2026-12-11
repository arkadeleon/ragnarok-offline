//
//  SettingsModel.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2024/1/3.
//

import Foundation
import Observation
import RagnarokDatabase
import RagnarokServerConfiguration
import rAthenaCommon
import rAthenaResources

private enum SettingsKey {
    static let isRemoteClientEnabled = "client.is_remote_client_enabled"
    static let remoteClientURL = "client.remote_client_url"
    static let serverAddress = "client.server_address"
    static let serverPort = "client.server_port"

    static let serverMode = "server.mode"
    static let serverConfigurationPreferences = "server.configuration_preferences"
    static let automaticallyRestartsServers = "server.automatically_restarts_servers"

    static let databaseMode = "database.mode"
}

@MainActor
@Observable
final class SettingsModel {
    #if PATRON_FEATURE
    let patron: PatronModel
    #endif

    @ObservationIgnored private let defaults: UserDefaults

    var isRemoteClientEnabled: Bool {
        didSet {
            defaults.set(isRemoteClientEnabled, forKey: SettingsKey.isRemoteClientEnabled)
        }
    }

    var remoteClientURL: URL? {
        didSet {
            defaults.set(remoteClientURL?.absoluteString, forKey: SettingsKey.remoteClientURL)
        }
    }

    var serverAddress: String {
        didSet {
            defaults.set(serverAddress, forKey: SettingsKey.serverAddress)
        }
    }

    var serverPort: String {
        didSet {
            defaults.set(serverPort, forKey: SettingsKey.serverPort)
        }
    }

    var serverMode: ServerMode {
        didSet {
            defaults.set(serverMode.rawValue, forKey: SettingsKey.serverMode)
        }
    }

    var serverConfigurationPreferences: ServerConfigurationPreferences {
        didSet {
            if let data = try? JSONEncoder().encode(serverConfigurationPreferences) {
                defaults.set(data, forKey: SettingsKey.serverConfigurationPreferences)
            }
        }
    }

    var automaticallyRestartsServers: Bool {
        didSet {
            defaults.set(automaticallyRestartsServers, forKey: SettingsKey.automaticallyRestartsServers)
        }
    }

    var databaseMode: DatabaseMode {
        didSet {
            defaults.set(databaseMode.rawValue, forKey: SettingsKey.databaseMode)
        }
    }

    init(defaults: UserDefaults = .standard) {
        #if PATRON_FEATURE
        self.patron = PatronModel()
        #endif

        self.defaults = defaults

        isRemoteClientEnabled = defaults.object(forKey: SettingsKey.isRemoteClientEnabled) as? Bool ?? false
        remoteClientURL = defaults.string(forKey: SettingsKey.remoteClientURL).flatMap(URL.init(string:))
        serverAddress = defaults.string(forKey: SettingsKey.serverAddress) ?? "127.0.0.1"
        serverPort = defaults.string(forKey: SettingsKey.serverPort) ?? "6900"

        serverMode = (defaults.object(forKey: SettingsKey.serverMode) as? Int).flatMap(ServerMode.init) ?? .renewal
        if let data = defaults.data(forKey: SettingsKey.serverConfigurationPreferences),
           let preferences = try? JSONDecoder().decode(ServerConfigurationPreferences.self, from: data) {
            serverConfigurationPreferences = preferences
        } else {
            serverConfigurationPreferences = ServerConfigurationPreferences()
        }
        automaticallyRestartsServers = defaults.bool(forKey: SettingsKey.automaticallyRestartsServers)

        databaseMode = defaults.string(forKey: SettingsKey.databaseMode).flatMap(DatabaseMode.init) ?? .renewal
    }

    func makeServerConfiguration() -> ServerConfiguration {
        let output = serverConfigurationPreferences.configuration(
            for: ServerConfigurationMode(serverMode)
        )
        return ServerConfiguration(output)
    }
}

extension ServerConfigurationMode {
    init(_ mode: ServerMode) {
        switch mode {
        case .prerenewal:
            self = .prerenewal
        case .renewal:
            self = .renewal
        }
    }
}

extension ServerConfiguration {
    init(_ output: ServerConfigurationOutput) {
        self.init(
            atcommands: output.atcommands,
            battle_conf: output.battleConf,
            char_conf: output.charConf,
            groups: output.groups,
            inter_conf: output.interConf,
            inter_server: output.interServer,
            log_conf: output.logConf,
            login_conf: output.loginConf,
            map_conf: output.mapConf,
            packet_conf: output.packetConf,
            script_conf: output.scriptConf,
            web_conf: output.webConf
        )
    }
}
