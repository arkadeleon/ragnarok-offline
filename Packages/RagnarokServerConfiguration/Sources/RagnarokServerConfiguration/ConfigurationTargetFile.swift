//
//  ConfigurationTargetFile.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

enum ConfigurationTargetFile: String, CaseIterable, Codable, Hashable, Sendable {
    case battleConf = "battle_conf"
    case charConf = "char_conf"
    case loginConf = "login_conf"
    case mapConf = "map_conf"
    case webConf = "web_conf"
    case interConf = "inter_conf"
}
