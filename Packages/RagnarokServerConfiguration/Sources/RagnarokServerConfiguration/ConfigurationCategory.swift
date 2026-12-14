//
//  ConfigurationCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/8.
//

enum ConfigurationCategory: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case experience
    case drops
    case commands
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

    var title: String {
        switch self {
        case .experience:
            String(localized: "category.experience.title", bundle: .module)
        case .drops:
            String(localized: "category.drops.title", bundle: .module)
        case .commands:
            String(localized: "category.commands.title", bundle: .module)
        case .player:
            String(localized: "category.player.title", bundle: .module)
        case .battle:
            String(localized: "category.battle.title", bundle: .module)
        case .monster:
            String(localized: "category.monster.title", bundle: .module)
        case .items:
            String(localized: "category.items.title", bundle: .module)
        case .pet:
            String(localized: "category.pet.title", bundle: .module)
        case .homunculus:
            String(localized: "category.homunculus.title", bundle: .module)
        case .party:
            String(localized: "category.party.title", bundle: .module)
        case .character:
            String(localized: "category.character.title", bundle: .module)
        }
    }

    var systemImage: String {
        switch self {
        case .experience:
            "sparkles"
        case .drops:
            "shippingbox"
        case .commands:
            "terminal"
        case .player:
            "person"
        case .battle:
            "bolt"
        case .monster:
            "flame"
        case .items:
            "hammer"
        case .pet:
            "pawprint"
        case .homunculus:
            "flask"
        case .party:
            "person.3"
        case .character:
            "person.text.rectangle"
        }
    }
}
