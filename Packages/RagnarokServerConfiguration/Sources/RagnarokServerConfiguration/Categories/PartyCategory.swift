//
//  PartyCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationCategory {
    static let party: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)

        return ConfigurationCategory(
            id: "party",
            title: String(localized: "category.party.title", bundle: .module),
            systemImage: "person.3",
            sections: [
                Section(
                    id: "party.general",
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "party_even_share_bonus",
                            sourceFile: "battle/party.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .percentage(base: 1), quickValues: [0, 10, 20, 50]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.party_even_share_bonus.title", bundle: .module),
                            description: String(localized: "field.battle_conf.party_even_share_bonus.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "party_item_share_type",
                            sourceFile: "battle/party.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.party_item_share_type.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.party_item_share_type.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.party_item_share_type.option.2", bundle: .module)),
                                .init(value: 3, title: String(localized: "field.battle_conf.party_item_share_type.option.3", bundle: .module)),
                            ]),
                            confDefault: .int(0),
                            title: String(localized: "field.battle_conf.party_item_share_type.title", bundle: .module),
                            description: String(localized: "field.battle_conf.party_item_share_type.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "show_party_share_picker",
                            sourceFile: "battle/party.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.show_party_share_picker.title", bundle: .module),
                            description: String(localized: "field.battle_conf.show_party_share_picker.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "display_party_name",
                            sourceFile: "battle/party.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.display_party_name.title", bundle: .module),
                            description: String(localized: "field.battle_conf.display_party_name.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "change_party_leader_samemap",
                            sourceFile: "battle/party.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.change_party_leader_samemap.title", bundle: .module),
                            description: String(localized: "field.battle_conf.change_party_leader_samemap.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
