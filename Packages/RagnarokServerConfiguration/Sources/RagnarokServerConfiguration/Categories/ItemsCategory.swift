//
//  ItemsCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/14.
//

extension ConfigurationField {
    static let rentalTransactionID = ID(target: .battleConf, key: "rental_transaction")
}

extension ConfigurationCategory {
    static let items: ConfigurationCategory = {
        let nonNegativeInt32Range = 0...Int(Int32.max)
        let rentalTransactionEnabled = ConfigurationField.Dependency(
            fieldID: ConfigurationField.rentalTransactionID,
            predicate: .equals(.bool(true))
        )

        return ConfigurationCategory(
            id: "items",
            title: String(localized: "category.items.title", bundle: .module),
            systemImage: "backpack",
            sections: [
                Section(
                    id: "items.crafting",
                    title: String(localized: "section.items.crafting.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "weapon_produce_rate",
                            sourceFile: "battle/items.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.weapon_produce_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.weapon_produce_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "potion_produce_rate",
                            sourceFile: "battle/items.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .multiplier(base: 100), quickValues: [50, 100, 150, 200]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.potion_produce_rate.title", bundle: .module),
                            description: String(localized: "field.battle_conf.potion_produce_rate.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "produce_item_name_input",
                            sourceFile: "battle/items.conf",
                            kind: .bitmask(
                                options: [
                                    .init(bit: 0x01, title: String(localized: "field.battle_conf.produce_item_name_input.bit.1", bundle: .module)),
                                    .init(bit: 0x02, title: String(localized: "field.battle_conf.produce_item_name_input.bit.2", bundle: .module)),
                                    .init(bit: 0x04, title: String(localized: "field.battle_conf.produce_item_name_input.bit.4", bundle: .module)),
                                    .init(bit: 0x08, title: String(localized: "field.battle_conf.produce_item_name_input.bit.8", bundle: .module)),
                                    .init(bit: 0x10, title: String(localized: "field.battle_conf.produce_item_name_input.bit.16", bundle: .module)),
                                    .init(bit: 0x80, title: String(localized: "field.battle_conf.produce_item_name_input.bit.128", bundle: .module)),
                                ],
                                hexEncoded: true
                            ),
                            confDefault: .int(0x03),
                            title: String(localized: "field.battle_conf.produce_item_name_input.title", bundle: .module),
                            description: String(localized: "field.battle_conf.produce_item_name_input.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "items.usage_summon",
                    title: String(localized: "section.items.usage_summon.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "item_use_interval",
                            sourceFile: "battle/items.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .milliseconds, quickValues: [0, 100, 500, 1000]),
                            confDefault: .int(100),
                            title: String(localized: "field.battle_conf.item_use_interval.title", bundle: .module),
                            description: String(localized: "field.battle_conf.item_use_interval.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "cashfood_use_interval",
                            sourceFile: "battle/items.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .milliseconds, quickValues: [0, 10_000, 30_000, 60_000]),
                            confDefault: .int(60_000),
                            title: String(localized: "field.battle_conf.cashfood_use_interval.title", bundle: .module),
                            description: String(localized: "field.battle_conf.cashfood_use_interval.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "dead_branch_active",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.dead_branch_active.title", bundle: .module),
                            description: String(localized: "field.battle_conf.dead_branch_active.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "random_monster_checklv",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.random_monster_checklv.title", bundle: .module),
                            description: String(localized: "field.battle_conf.random_monster_checklv.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "items.cards_effects",
                    title: String(localized: "section.items.cards_effects.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "autospell_stacking",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.autospell_stacking.title", bundle: .module),
                            description: String(localized: "field.battle_conf.autospell_stacking.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "gtb_sc_immunity",
                            sourceFile: "battle/items.conf",
                            kind: .int(range: nonNegativeInt32Range, unit: .percentage(base: 1), quickValues: [0, 25, 50, 100]),
                            confDefault: .int(50),
                            title: String(localized: "field.battle_conf.gtb_sc_immunity.title", bundle: .module),
                            description: String(localized: "field.battle_conf.gtb_sc_immunity.description", bundle: .module)
                        ),
                    ]
                ),
                Section(
                    id: "items.equipment_rental",
                    title: String(localized: "section.items.equipment_rental.title", bundle: .module),
                    fields: [
                        ConfigurationField(
                            target: .battleConf,
                            key: "allow_consume_restricted_item",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            title: String(localized: "field.battle_conf.allow_consume_restricted_item.title", bundle: .module),
                            description: String(localized: "field.battle_conf.allow_consume_restricted_item.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "allow_equip_restricted_item",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.allow_equip_restricted_item.title", bundle: .module),
                            description: String(localized: "field.battle_conf.allow_equip_restricted_item.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "default_bind_on_equip",
                            sourceFile: "battle/items.conf",
                            kind: .enumeration(options: [
                                .init(value: 0, title: String(localized: "field.battle_conf.default_bind_on_equip.option.0", bundle: .module)),
                                .init(value: 1, title: String(localized: "field.battle_conf.default_bind_on_equip.option.1", bundle: .module)),
                                .init(value: 2, title: String(localized: "field.battle_conf.default_bind_on_equip.option.2", bundle: .module)),
                                .init(value: 3, title: String(localized: "field.battle_conf.default_bind_on_equip.option.3", bundle: .module)),
                                .init(value: 4, title: String(localized: "field.battle_conf.default_bind_on_equip.option.4", bundle: .module)),
                            ]),
                            confDefault: .int(4),
                            title: String(localized: "field.battle_conf.default_bind_on_equip.title", bundle: .module),
                            description: String(localized: "field.battle_conf.default_bind_on_equip.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "rental_transaction",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(true),
                            title: String(localized: "field.battle_conf.rental_transaction.title", bundle: .module),
                            description: String(localized: "field.battle_conf.rental_transaction.description", bundle: .module)
                        ),
                        ConfigurationField(
                            target: .battleConf,
                            key: "rental_item_novalue",
                            sourceFile: "battle/items.conf",
                            kind: .bool(format: .yesNo),
                            confDefault: .bool(false),
                            dependencies: [rentalTransactionEnabled],
                            title: String(localized: "field.battle_conf.rental_item_novalue.title", bundle: .module),
                            description: String(localized: "field.battle_conf.rental_item_novalue.description", bundle: .module)
                        ),
                    ]
                ),
            ]
        )
    }()
}
