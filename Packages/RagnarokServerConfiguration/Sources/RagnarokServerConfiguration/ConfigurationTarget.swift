//
//  ConfigurationTarget.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

enum ConfigurationTarget: String, CaseIterable, Codable, Hashable, Sendable {
    case battleConf = "battle_conf"
    case charConf = "char_conf"
    case loginConf = "login_conf"
    case mapConf = "map_conf"
    case webConf = "web_conf"
    case interConf = "inter_conf"
    case groupsCommands = "groups_commands"
    case groupsPermissions = "groups_permissions"
}
