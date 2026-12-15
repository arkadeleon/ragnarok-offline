//
//  ServerConfigurationOutput.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

public struct ServerConfigurationOutput: Equatable, Hashable, Sendable {
    public internal(set) var atcommands: String? = nil
    public internal(set) var battleConf: String? = nil
    public internal(set) var charConf: String? = nil
    public internal(set) var groups: String? = nil
    public internal(set) var interConf: String? = nil
    public internal(set) var interServer: String? = nil
    public internal(set) var logConf: String? = nil
    public internal(set) var loginConf: String? = nil
    public internal(set) var mapConf: String? = nil
    public internal(set) var packetConf: String? = nil
    public internal(set) var scriptConf: String? = nil
    public internal(set) var webConf: String? = nil
}
