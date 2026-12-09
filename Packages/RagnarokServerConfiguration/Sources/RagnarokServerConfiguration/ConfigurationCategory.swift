//
//  ConfigurationCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

enum ConfigurationCategory: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case experience
    case drops
    case player
    case battle
    case monster
    case items
    case pet
    case homunculus
    case party
    case character

    var id: String {
        rawValue
    }
}
